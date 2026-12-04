namespace :active_storage do
  desc "Purge unattached Active Storage blobs older than 2 days"

  task purge_unattached: :environment do
    blobs = ActiveStorage::Blob.unattached
                             .where(created_at: ...2.days.ago)

    puts "Found #{blobs.count} unattached files."

    blobs.find_each do |blob|
      blob.purge
    end

    puts "Cleanup completed successfully."
  end
end
