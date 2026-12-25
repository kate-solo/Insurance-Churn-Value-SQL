select policy_id from {{ ref('stg_policy_year') }} where earned_premium < 0 or earned_premium > premium + 0.001 or premium <= 0
