-- The page of the work ahead: every item, each with an anchor by its id, as reStructuredText. The page is the md column (`ikb compose`).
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
        'Backlog',
        '======='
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
          ) > 1 THEN ''
        END,
        '',
        '.. _'
        || id
        || ':',
        '',
        title,
        repeat('-', strlen(title)),
        chr(10)
        || 'Status'
        || chr(10)
        || '    '
        || status,
        chr(10)
        || 'Note'
        || chr(10)
        || '    '
        || replace(
          regexp_replace(note, '`+([^`]+)`+', '``\1``', 'g'),
          chr(10),
          chr(10)
          || '    '
        ),
        chr(10)
        || 'Waits'
        || chr(10)
        || '    '
        || replace(
          regexp_replace(waits, '`+([^`]+)`+', '``\1``', 'g'),
          chr(10),
          chr(10)
          || '    '
        ),
        chr(10)
        || 'About'
        || chr(10)
        || '    '
        || about,
        chr(10)
        || 'Opened'
        || chr(10)
        || '    '
        || opened
      )
    FROM
      backlog
  )
ORDER BY
  place;
