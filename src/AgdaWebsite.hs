{-# LANGUAGE BlockArguments #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TypeApplications #-}

module AgdaWebsite
  ( rules,
    mkContext,
  )
where

import qualified AgdaWebsite.Testimonial as Testimonial
import Data.Aeson
import qualified Data.ByteString.Lazy as BL
import Data.Time.Calendar
import Data.Time.Clock
import Hakyll
import System.FilePath.Posix

rules :: Context String -> Rules ()
rules ctx = do
  --

  -- static files

  match "img/*" do
    route idRoute
    compile copyFileCompiler

  match "css/*" do
    route idRoute
    compile compressCssCompiler

  match "js/*" do
    route idRoute
    compile copyFileCompiler

  match "fonts/*" do
    route idRoute
    compile copyFileCompiler

  match "*.pdf" do
    route idRoute
    compile copyFileCompiler

  -- templates

  match "templates/*" $
    compile templateCompiler

  -- testimonials

  match "testimonials/logos/*" do
    route idRoute
    compile copyFileCompiler

  match "testimonials/*.yaml" do
    compile Testimonial.compiler

  create ["testimonials.json"] do
    route idRoute
    compile do
      testimonials <- loadAll @Testimonial.Testimonial "testimonials/*.yaml"
      item <- (makeItem . BL.unpack . encode . map itemBody) testimonials
      _ <- saveSnapshot "_final" item
      pure item

  -- index

  match "index.html" do
    route idRoute
    compile do
      testimonials <- loadAll @Testimonial.Testimonial "testimonials/*.yaml"
      let indexCtx =
            mconcat
              [ listField "testimonials" Testimonial.context (pure testimonials),
                ctx
              ]
      defCompiler indexCtx

  -- markdown

  match ("**/*.markdown" .||. "*.markdown") do
    route cleanRoute
    compile $ mdCompiler ctx

  -- redirect

  version "redirects" $
    createRedirects
      [ ("humor/index.html", "https://wiki.haskell.org/Humor"),
        ("hat/index.html", "https://wiki.haskell.org/Hat"),
        ("development/views.html", "http://web.archive.org/web/20040107202217/http://haskell.org/development/views.html")
      ]

  --
  pure ()

mdCompiler :: Context String -> Compiler (Item String)
mdCompiler ctx =
  pandocCompiler
    >>= applyAsTemplate ctx
    >>= loadAndApplyTemplate "templates/default.html" ctx
    >>= relativizeUrls

defCompiler :: Context String -> Compiler (Item String)
defCompiler ctx =
  getResourceBody
    >>= applyAsTemplate ctx
    >>= loadAndApplyTemplate "templates/default.html" ctx
    >>= relativizeUrls

mkContext :: IO (Context String)
mkContext = do
  (year, _, _) <- toGregorian . utctDay <$> getCurrentTime
  return $
    constField "year" (show year)
      <> dropIndexHtml
      <> defaultContext

cleanRoute :: Routes
cleanRoute =
  customRoute $
    (\(p, _) -> p </> "index" <.> "html") . splitExtension . toFilePath

dropIndexHtml :: Context a
dropIndexHtml = mapContext transform (urlField "url")
  where
    transform url = case splitFileName url of
      (p, "index.html") -> takeDirectory p
      _ -> url
