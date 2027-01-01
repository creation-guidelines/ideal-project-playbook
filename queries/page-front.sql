-- The front page of docs/: each page with how much it holds, as reStructuredText. The page is the md column (`ikb compose`).
WITH
  line (seq, md) AS (
    SELECT
      1,
      '- `Backlog <backlog.rst>`__: '
      || count(*)
    FROM
      backlog
    UNION ALL
    SELECT
      2,
      '- `Concepts <concepts.rst>`__: '
      || count(*)
    FROM
      concepts
    UNION ALL
    SELECT
      3,
      '- `Kinds <kinds.rst>`__: '
      || count(*)
    FROM
      kinds
    UNION ALL
    SELECT
      4,
      '- `Session Log <session_log.rst>`__: '
      || count(*)
    FROM
      session_log
    UNION ALL
    SELECT
      5,
      '- `Sources <sources.rst>`__: '
      || count(*)
    FROM
      sources
    UNION ALL
    SELECT
      6,
      '- `Thing Questions <thing_questions.rst>`__: '
      || count(*)
    FROM
      thing_questions
  )
SELECT
  concat_ws(
    chr(10),
    '.. Written by ikb compose from the rows: change those, not this page.',
    '',
    'Index',
    '=====',
    '',
    string_agg(
      md,
      chr(10)
      ORDER BY
        seq
    )
  ) AS md
FROM
  line;
