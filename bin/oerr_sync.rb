OerrSyncTrail.where(synced: false).order(id: :desc).limit(500).each do | o |
  begin
    OerrService.push_to_oerr(o)
  rescue StandardError => e
    puts "Error - Moving to the next trail: #{e}"
  end
end