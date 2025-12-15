{-# LANGUAGE BlockArguments #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TypeApplications #-}

{- HLINT ignore "Use const" -}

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
import Data.List (stripPrefix)
import Data.Maybe (isJust)
import Data.Time.Calendar
import Data.Time.Clock
import Hakyll
import System.FilePath.Posix
import Text.Pandoc

rules :: Context String -> Rules ()
rules rootCtx = do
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

  match "example/*.md" do
    route idRoute
    compile do
      pandocCompilerWith
        defaultHakyllReaderOptions
          { readerExtensions =
              readerExtensions defaultHakyllReaderOptions
                & enableExtension Ext_smart
          }
        defaultHakyllWriterOptions
          { writerHTMLMathMethod = MathJax ""
          }
        >>= saveSnapshot "content"
  
  match "useCase/*.md" do
    route idRoute
    compile do
      pandocCompilerWith
        defaultHakyllReaderOptions
          { readerExtensions =
              readerExtensions defaultHakyllReaderOptions
                & enableExtension Ext_smart
          }
        defaultHakyllWriterOptions
          { writerHTMLMathMethod = MathJax ""
          }
        >>= saveSnapshot "content"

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

  -- index

  match "index.html" do
    route idRoute
    compile do
      testimonials <- loadAll @Testimonial.Testimonial "testimonial/*.yaml"
      partials <- loadAll @String "partial/*.md"
      examples <- loadAllSnapshots "example/*.md" "content"
      useCases <- loadAllSnapshots "useCase/*.md" "content"

      let indexCtx =
            mconcat
              [ listField "testimonials" Testimonial.context (pure testimonials),
                partials & foldMap \partial ->
                  let baseName = partial & itemIdentifier & toFilePath & toBaseName
                   in field baseName (\_ -> loadBody $ partial & itemIdentifier),
                listField
                  "examples"
                  ( mconcat
                      [ field "key" \item -> pure $ item & itemIdentifier & toFilePath & toBaseName,
                        defaultContext
                      ]
                  )
                  (return examples),
                listField
                  "useCases"
                  ( mconcat
                      [ field "key" \item -> pure $ item & itemIdentifier & toFilePath & toBaseName,
                        defaultContext
                      ]
                  )
                  (return useCases),
                boolField "is_home" $ const True,
                rootCtx
              ]
      compileHtml indexCtx

  -- pages

  match "*.md" do
    route cleanRoute
    compile $ compileMarkdown rootCtx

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
