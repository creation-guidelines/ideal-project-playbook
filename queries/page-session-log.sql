-- The page of the session log: what was done, considered and rejected, as it was recorded, each with an anchor by its id, as reStructuredText. The page is the md column (`ikb compose`).
SELECT
  md
FROM
  (
    SELECT
      -1 AS place,
      concat_ws(
        chr(10),
        '.. Written by ikb compose from the rows: change those, not this page.',
        '',
        'Session Log',
        '==========='
      ) AS md
    UNION ALL
    SELECT
      rowid,
      concat_ws(
        chr(10),
        CASE
          WHEN row_number() OVER (
            ORDER BY
              rowid
          ) > 1 THEN chr(10)
          || '----'
          || chr(10)
        END,
        '',
        '.. _'
        || id
        || ':',
        '',
        title,
        repeat('-', strlen(title)),
        chr(10)
        || 'Entry date'
        || chr(10)
        || '    '
        || entry_date,
        chr(10)
        || 'Done'
        || chr(10)
        || '    '
        || replace(
          regexp_replace(nullif(done, ''), '`+([^`]+)`+', '``\1``', 'g'),
          chr(10),
          chr(10)
          || '    '
        ),
        chr(10)
        || 'Considered'
        || chr(10)
        || '    '
        || replace(
          regexp_replace(
            nullif(considered, ''),
            '`+([^`]+)`+',
            '``\1``',
            'g'
          ),
          chr(10),
          chr(10)
          || '    '
        ),
        chr(10)
        || 'Rejected'
        || chr(10)
        || '    '
        || replace(
          regexp_replace(
            nullif(rejected, ''),
            '`+([^`]+)`+',
            '``\1``',
            'g'
          ),
          chr(10),
          chr(10)
          || '    '
        ),
        chr(10)
        || 'About'
        || chr(10)
        || '    '
        || about
      )
    FROM
      session_log
  )
ORDER BY
  place;
