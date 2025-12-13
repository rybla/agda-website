{-# LANGUAGE BlockArguments #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TypeApplications #-}

module AgdaWebsite
  ( rules,
    createContext,
  )
where

import qualified AgdaWebsite.Testimonial as Testimonial
import AgdaWebsite.Utility
import Control.Monad
import Data.Aeson
import qualified Data.ByteString.Lazy as BL
import Data.Function
import Data.Functor
import Data.Time.Calendar
import Data.Time.Clock
import Hakyll
import System.FilePath.Posix
import Text.Pandoc

rules :: Context String -> Rules ()
rules ctx = do
  --

  -- static files

  match "partial/*.md" do
    compile
      ( pandocCompilerWith
          defaultHakyllReaderOptions
            { readerExtensions =
                readerExtensions defaultHakyllReaderOptions
                  & enableExtension Ext_smart
            }
          defaultHakyllWriterOptions
            { writerHTMLMathMethod = MathJax ""
            }
      )

  match "example/html/*" do
    route idRoute
    compile copyFileCompiler

  match "img/*" do
    route idRoute
    compile copyFileCompiler

  match "css/*" do
    route idRoute
    compile compressCssCompiler

  match "js/*" do
    route idRoute
    compile copyFileCompiler

  match "font/*" do
    route idRoute
    compile copyFileCompiler

  match "*.pdf" do
    route idRoute
    compile copyFileCompiler

  match "favicon.ico" do
    route idRoute
    compile copyFileCompiler

  -- templates

  match "template/*" $
    compile templateCompiler

  -- testimonials

  match "testimonial/logos/*" do
    route idRoute
    compile copyFileCompiler

  match "testimonial/*.yaml" do
    compile Testimonial.compileTestimonial

  create ["testimonials.json"] do
    route idRoute
    compile do
      testimonials <- loadAll @Testimonial.Testimonial "testimonial/*.yaml"
      item <- (makeItem . BL.unpack . encode . map itemBody) testimonials
      void $ saveSnapshot "_final" item
      pure item

  -- index

  match "index.html" do
    route idRoute
    compile do
      testimonials <- loadAll @Testimonial.Testimonial "testimonial/*.yaml"
      partials <- loadAll @String "partial/*.md"

      -- partials <-

      let indexCtx =
            mconcat
              [ listField "testimonials" Testimonial.context (pure testimonials),
                mconcat
                  ( partials <&> \partial ->
                      let baseName = partial & itemIdentifier & toFilePath & toBaseName
                       in field baseName (\_ -> loadBody (partial & itemIdentifier))
                  ),
                -- field "introduction" (\_ -> loadBody "partial/introduction.md"),
                -- field "miscellaneous" (\_ -> loadBody "partial/miscellaneous.md"),
                -- field "example-associativity" (\_ -> loadBody "partial/associativity.md"),
                boolField "isHome" (pure True),
                ctx
              ]
      compileHtml indexCtx

  -- pages

  match "*.md" do
    route cleanRoute
    compile $ compileMarkdown ctx

  -- redirect

  -- version "redirects" $
  --   createRedirects
  --     [ ("humor/index.html", "https://wiki.haskell.org/Humor"),
  --       ("hat/index.html", "https://wiki.haskell.org/Hat"),
  --       ("development/views.html", "http://web.archive.org/web/20040107202217/http://haskell.org/development/views.html")
  --     ]

  --
  pure ()

compileMarkdown :: Context String -> Compiler (Item String)
compileMarkdown ctx =
  pandocCompiler
    >>= applyAsTemplate ctx
    >>= loadAndApplyTemplate "template/default.html" ctx
    >>= relativizeUrls

compileHtml :: Context String -> Compiler (Item String)
compileHtml ctx =
  getResourceBody
    >>= applyAsTemplate ctx
    >>= loadAndApplyTemplate "template/default.html" ctx
    >>= relativizeUrls

createContext :: IO (Context String)
createContext = do
  (year, month, day) <- toGregorian . utctDay <$> Data.Time.Clock.getCurrentTime
  return . mconcat $
    [ constField "year" (show year),
      constField "month" (show month),
      constField "day" (show day),
      mapContext
        ( \url -> case splitFileName url of
            (p, "index.html") -> takeDirectory p
            _ -> url
        )
        (urlField "url"),
      defaultContext
    ]

cleanRoute :: Routes
cleanRoute =
  customRoute $
    (\(p, _) -> p </> "index" <.> "html") . splitExtension . toFilePath
