# frozen_string_literal: true

module Core
  module Repos
    class EntryRepo < Core::DB::Repo
      # Creates an entry and returns it.
      #
      # @return [Core::Structs::Entry]
      def create(attrs)
        entries.changeset(:create, attrs).commit
      end

      # Updates an entry and returns it.
      #
      # @return [Core::Structs::Entry]
      def update(id, attrs)
        entries.by_pk(id).changeset(:update, attrs).commit
      end

      # Deletes an entry.
      #
      # @return [void]
      def delete(id)
        entries.by_pk(id).delete
      end

      # Returns the entry if the user wrote it. For anyone else, it raises as for an unknown
      # entry.
      #
      # @return [Core::Structs::Entry]
      def get_authored(id, user_id)
        entries.by_pk(id).authored_by(user_id).one!
      end

      # Returns true if the user has an entry for the cafe.
      #
      # @return [Boolean]
      def any?(user_id:, cafe_id:)
        entries.where(user_id:, cafe_id:).exist?
      end
    end
  end
end
