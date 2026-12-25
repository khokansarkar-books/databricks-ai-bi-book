-- retail-lab 05: starter test set for Chapter 6
-- Five questions with independent reference SQL, and two recorded runs in which one test
-- regresses, so listing 6.8 has something to find. Replace the runs with your own results.

INSERT OVERWRITE retail.validation.test_questions
  (test_id, category, surface, persona, question_text, reference_sql, tolerance_pct, owner, added_on)
VALUES
  ('T01', 'direct', 'both', 'south_planner',
   'What was the stockout rate by region last week?',
   'See listing 6.3', 0.0, 'analytics_owner', current_date()),
  ('T02', 'direct', 'genie', 'south_planner',
   'Which stores had the most stockouts last week?',
   'Adapt listing 6.3: GROUP BY i.store_id instead of s.region, ORDER BY stockout_rate DESC, LIMIT 10', 0.0, 'analytics_owner', current_date()),
  ('T03', 'ambiguous', 'genie', 'south_planner',
   'How bad were stockouts recently?',
   'Expected behaviour: uses the last complete trading week and shows rate and ranged days', 0.0, 'analytics_owner', current_date()),
  ('T04', 'date_boundary', 'both', 'north_ops_manager',
   'What was net sales in the first trading week of June?',
   'SELECT SUM(net_amount) FROM retail.gold.sales_activity WHERE activity_date BETWEEN DATE''2026-06-01'' AND DATE''2026-06-07''', 0.5, 'finance_owner', current_date()),
  ('T05', 'permission', 'dashboard', 'north_ops_manager',
   'Can a North manager see South stores?',
   'Expected: zero South rows when run as the North test account', 0.0, 'platform_owner', current_date());

INSERT OVERWRITE retail.validation.test_results
VALUES
  ('T01', 'genie', 'run-001', current_timestamp() - INTERVAL 7 DAYS, true,  NULL),
  ('T02', 'genie', 'run-001', current_timestamp() - INTERVAL 7 DAYS, true,  NULL),
  ('T03', 'genie', 'run-001', current_timestamp() - INTERVAL 7 DAYS, true,  NULL),
  ('T01', 'genie', 'run-002', current_timestamp() - INTERVAL 1 DAY,  true,  NULL),
  ('T02', 'genie', 'run-002', current_timestamp() - INTERVAL 1 DAY,  false, 'Ranked by stockout days instead of rate'),
  ('T03', 'genie', 'run-002', current_timestamp() - INTERVAL 1 DAY,  true,  NULL);
