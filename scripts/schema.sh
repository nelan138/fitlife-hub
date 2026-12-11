# Source from the project root with sql_admin configured for the local container.
apply_club_schema() {
  local database="$1" file
  local sql_dir=server/sql proc_dir=server/sql/procedures
  local -a schema_files=(
    "$sql_dir/create-tables.sql"
    "$sql_dir/upgrade-schema.sql"
    "$sql_dir/app-support.sql"
    "$sql_dir/schema-objects.sql"
  )
  # Load procedures called by other procedures before the feature files that use them.
  local -a prerequisites=(
    "$proc_dir/employment/RequireEmploymentExecutive.sql"
    "$proc_dir/reporting/RequireReportingStaff.sql"
    "$proc_dir/training/CloseExpiredVisits.sql"
    "$proc_dir/training/GetTrainingBookings.sql"
    "$proc_dir/commerce/RefreshClubLoyalty.sql"
    "$proc_dir/commerce/GetCommerceReceipt.sql"
  )
  local -A loaded=()
  {
    for file in "${schema_files[@]}" "${prerequisites[@]}" "$proc_dir"/*/*.sql \
        "$sql_dir/sample-accounts.sql" "$sql_dir/sample-club.sql"; do
      if [[ -n ${loaded[$file]:-} ]]; then continue; fi
      loaded["$file"]=1
      cat "$file" || return 1
      printf '\nGO\n'
    done
  } | sql_admin -d "$database"
}
