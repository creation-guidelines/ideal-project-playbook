-- The page of the kinds of things there are, each with an anchor by its id, as reStructuredText. The page is the md column (`ikb compose`).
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
        'Kinds',
        '====='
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
        || 'What'
        || chr(10)
        || '    '
        || replace(
          regexp_replace(what, '`+([^`]+)`+', '``\1``', 'g'),
          chr(10),
          chr(10)
          || '    '
        )
      )
    FROM
      kinds
  )
ORDER BY
  place;
