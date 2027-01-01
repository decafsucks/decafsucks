# frozen_string_literal: true

module Admin
  module Actions
    module Cafes
      module Merge
        # Merges a cafe into the cafe in the `into_cafe_id` param, after the admin confirms it on
        # the {New} page. The admin then goes to the kept cafe's page.
        class Create < Admin::Action
          include Deps[merge_cafe: "core.cafes.operations.merge"]

          params do
            required(:cafe_id).filled(:integer)
            required(:into_cafe_id).filled(:integer)
          end

          def handle(request, response)
            halt_error(400, response:) unless request.params.valid?

            request.params => {cafe_id:, into_cafe_id:}

            result = merge_cafe.call(cafe_id:, into_cafe_id:)

            case result
            in Success(merged)
              response.flash[:notice] = notice(merged)
              response.redirect_to(routes.path(:admin_cafe, id: merged.into_cafe.id))
            in Failure[:same_cafe]
              halt_error(400, response:)
            end
          end

          private

          # Such as "Merged Seven Seed (12 Smith St) into Seven Seeds. 3 entries moved."
          def notice(merged)
            moved =
              case merged.entry_count
              when 0 then "No entries moved."
              when 1 then "1 entry moved."
              else "#{merged.entry_count} entries moved."
              end

            "Merged #{merged.merged_cafe.name} (#{merged.merged_cafe.address}) into #{merged.into_cafe.name}. #{moved}"
          end
        end
      end
    end
  end
end
