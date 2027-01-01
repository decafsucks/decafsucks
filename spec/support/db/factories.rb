require "rom-factory"

# Patch rom-factory to use the app inflector
class ROM::Factory::Factories
  module Fixes
    def infer_factory_name(name)
      Hanami.app["inflector"].singularize(name).to_sym
    end

    def infer_relation(name)
      Hanami.app["inflector"].pluralize(name).to_sym
    end
  end

  prepend Fixes
end

module Test
  # Factories for the app's relations (see `app/relations/`). Define them in `spec/factories/`.
  Factories = ROM::Factory.configure { |config|
    config.rom = Hanami.app["db.rom"]
  }

  Dir[SPEC_ROOT.join("factories", "**", "*.rb")].each { require(_1) }

  module DB
    # Provides a `factory` helper that builds structs from the given slice's `Structs` namespace, so
    # that records built in a slice's specs match the structs that slice's repos return.
    class FactoryHelper < Module
      STRUCT_MODULE_NAME = :Structs

      attr_reader :slice

      def initialize(slice = nil)
        @slice = slice || Hanami.app

        struct_namespace = self.struct_namespace
        define_method(:factory) do
          struct_namespace ? Test::Factories.struct_namespace(struct_namespace) : Test::Factories
        end
      end

      private

      def struct_namespace
        return @struct_namespace if instance_variable_defined?(:@struct_namespace)

        @struct_namespace =
          if slice.namespace.const_defined?(STRUCT_MODULE_NAME)
            slice.namespace.const_get(STRUCT_MODULE_NAME)
          end
      end
    end
  end
end
