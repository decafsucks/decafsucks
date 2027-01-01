# frozen_string_literal: true

RSpec.describe Geocoding::Services::LocationIQ do
  # These examples replay responses recorded from the real LocationIQ API. VCR matches each request
  # by its URL, so they also check the params that the adapter sends. To record them again:
  #
  #   VCR_RECORD=1 LOCATION_IQ_API_KEY=<your key> bundle exec rspec spec/slices/geocoding/services/location_iq_spec.rb
  context "with recorded responses" do
    subject(:service) { Geocoding::Slice["services.location_iq"] }

    # Stay under LocationIQ's limit of requests per second while recording.
    after { sleep 1 if ENV.key?("VCR_RECORD") }

    describe "#search" do
      it "finds a place by name", :vcr do
        results = service.search("Sydney Opera House")

        expect(results.length).to eq 2
        expect(results.first).to have_attributes(
          provider: "location_iq",
          display_name: "Sydney Opera House, 2, Macquarie Street, Quay Quarter, Sydney, New South Wales, 2000, Australia",
          lat: BigDecimal("-33.8571980"),
          lng: BigDecimal("151.2151234"),
          precision: "exact",
          street: "Macquarie Street",
          locality: "Sydney",
          region: "New South Wales",
          country_code: "AU"
        )
        # The suburb and the city are both "Sydney", so the address names it once.
        expect(results.first.address_label).to eq "2 Macquarie Street, Sydney, New South Wales 2000, Australia"
        # The second result is a rock in Colorado with the same name, matched at the county level.
        expect(results.last).to have_attributes(precision: "area", country_code: "US")
      end

      it "finds an exact address", :vcr do
        result = service.search("114 Berkeley Street, Carlton, Victoria, Australia").first

        expect(result).to have_attributes(
          display_name: "Seven Seeds, 114, Berkeley Street, Carlton, Melbourne, Victoria, 3053, Australia",
          lat: BigDecimal("-37.8028349"),
          lng: BigDecimal("144.9590354"),
          precision: "exact",
          house_number: "114",
          street: "Berkeley Street",
          suburb: "Carlton",
          locality: "Melbourne",
          postcode: "3053",
          country: "Australia",
          # The service's text starts with the cafe's name. Our address does not.
          address_label: "114 Berkeley Street, Carlton, Melbourne, Victoria 3053, Australia"
        )
        expect(result.bounds).to have_attributes(
          south: -37.8028849, north: -37.8027849, west: 144.9589854, east: 144.9590854
        )
      end

      it "finds a cafe by its name and suburb", :vcr do
        result = service.search("Seven Seeds, Carlton, Victoria, Australia").first

        expect(result).to have_attributes(
          display_name: "Seven Seeds, 114, Berkeley Street, Carlton, Melbourne, Victoria, 3053, Australia",
          lat: BigDecimal("-37.8028349"),
          lng: BigDecimal("144.9590354"),
          precision: "exact"
        )
      end

      it "finds a street with no house number", :vcr do
        results = service.search("Berkeley Street, Carlton, Victoria, Australia")

        expect(results.length).to eq 2
        expect(results.first).to have_attributes(
          display_name: "Berkeley Street, Carlton, Melbourne, Victoria, 3053, Australia",
          precision: "street",
          street: "Berkeley Street"
        )
      end

      it "finds a suburb", :vcr do
        result = service.search("Carlton, Victoria, Australia").first

        # This place has no city, so the locality comes from its town.
        expect(result).to have_attributes(
          display_name: "Carlton, Victoria, Australia",
          precision: "area",
          street: nil,
          locality: "Carlton",
          region: "Victoria",
          country_code: "AU",
          address_label: "Carlton, Victoria, Australia"
        )
        expect(result.bounds).to have_attributes(
          south: -37.80791, north: -37.79226, west: 144.958471, east: 144.975716
        )
      end

      it "finds no place for a query that matches nothing", :vcr do
        expect(service.search("zzxqvkj qwpzzx 918273")).to eq []
      end
    end

    describe "#reverse" do
      # A `BigDecimal` must reach the service as a plain decimal, not as "-0.338568e2". The recorded
      # request has the plain decimal, so these examples fail if that changes.
      it "finds the place at a point", :vcr do
        results = service.reverse(BigDecimal("-33.8568"), BigDecimal("151.2153"))

        expect(results.length).to eq 1
        expect(results.first).to have_attributes(
          provider: "location_iq",
          display_name: "2, Macquarie Street, Quay Quarter, Sydney, New South Wales, 2000, Australia",
          lat: BigDecimal("-33.8566719"),
          lng: BigDecimal("151.2156540"),
          precision: "exact",
          street: "Macquarie Street",
          locality: "Sydney",
          region: "New South Wales",
          country_code: "AU"
        )
      end

      it "finds the street at a point", :vcr do
        result = service.reverse(BigDecimal("-37.8017"), BigDecimal("144.9627")).first

        expect(result).to have_attributes(
          display_name: "31, Lincoln Square North, Carlton, Melbourne, Victoria, Australia",
          precision: "exact",
          street: "Lincoln Square North",
          locality: "Carlton",
          region: "Victoria",
          country_code: "AU",
          address_label: "31 Lincoln Square North, Carlton, Victoria, Australia"
        )
      end

      it "finds no place at a point in the open ocean", :vcr do
        expect(service.reverse(0, 0)).to eq []
      end
    end
  end

  # These examples cover what a recording cannot: failures, and responses that the recordings above
  # do not happen to have.
  context "with stubbed responses" do
    subject(:service) {
      described_class.new(api_key: "test-key", user_agent: "Test Agent", adapter: [:test, stubs])
    }

    let(:stubs) { Faraday::Adapter::Test::Stubs.new }
    let(:json) { {"Content-Type" => "application/json"} }

    describe "#search" do
      it "leaves the address parts empty when the place has no address" do
        body = '[{"lat":"57.15","lon":"24.85","display_name":"Sigulda, Latvia"}]'
        stubs.get("/v1/search") { [200, json, body] }

        expect(service.search("sigulda").first).to have_attributes(
          street: nil, locality: nil, region: nil, country_code: nil, bounds: nil, precision: "area"
        )
      end

      # No recording has this level. It is in LocationIQ's documentation.
      it "makes a building exact" do
        body = '[{"lat":"40.7","lon":"-74.0","display_name":"260, Broadway","matchquality":{"matchlevel":"building"}}]'
        stubs.get("/v1/search") { [200, json, body] }

        expect(service.search("260 broadway").first).to have_attributes(precision: "exact")
      end

      it "raises a service error for an error response" do
        stubs.get("/v1/search") { [401, json, '{"error":"Invalid key"}'] }

        expect { service.search("sigulda") }.to raise_error(Geocoding::Services::Error, /401/)
      end

      it "raises a service error for a server error without a JSON body" do
        stubs.get("/v1/search") { [500, {"Content-Type" => "text/html"}, "<h1>Oops</h1>"] }

        expect { service.search("sigulda") }.to raise_error(Geocoding::Services::Error, /500/)
      end

      it "raises a service error for a timeout" do
        stubs.get("/v1/search") { raise Faraday::TimeoutError }

        expect { service.search("sigulda") }.to raise_error(Geocoding::Services::Error, /request failed/)
      end
    end

    describe "#reverse" do
      # A reverse result has no `matchquality` object, so its precision comes from its address. The
      # recordings above only have results with a house number.
      describe "precision with no house number" do
        let(:place) {
          {"lat" => "40.7", "lon" => "-74.0", "display_name" => "Broadway", "address" => {"road" => "Broadway"}}
        }

        def precision_of(body)
          stubs.get("/v1/reverse") { [200, json, JSON.generate(body)] }
          service.reverse(40.7128, -74.006).first.precision
        end

        it "is a street for a highway" do
          expect(precision_of(place.merge("class" => "highway"))).to eq "street"
        end

        it "is an area otherwise" do
          expect(precision_of(place.merge("class" => "boundary"))).to eq "area"
        end
      end

      it "raises a service error for an error response" do
        stubs.get("/v1/reverse") { [429, json, '{"error":"Rate Limited Second"}'] }

        expect { service.reverse(0, 0) }.to raise_error(Geocoding::Services::Error, /429/)
      end
    end
  end
end
