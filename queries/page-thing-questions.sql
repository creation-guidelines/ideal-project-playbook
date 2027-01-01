-- The page of the questions every thing answers, each with an anchor by its id, as reStructuredText. The page is the md column (`ikb compose`).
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
        'Thing Questions',
        '==============='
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
        id,
        repeat('-', strlen(id)),
        chr(10)
        || 'Seq'
        || chr(10)
        || '    '
        || seq,
        chr(10)
        || 'Ask'
        || chr(10)
        || '    '
        || replace(
          regexp_replace(ask, '`+([^`]+)`+', '``\1``', 'g'),
          chr(10),
          chr(10)
          || '    '
        ),
        chr(10)
        || 'Means'
        || chr(10)
        || '    '
        || replace(
          regexp_replace(means, '`+([^`]+)`+', '``\1``', 'g'),
          chr(10),
          chr(10)
          || '    '
        ),
        chr(10)
        || 'Answered by'
        || chr(10)
        || '    '
        || answered_by
      )
    FROM
      thing_questions
  )
ORDER BY
  place;
