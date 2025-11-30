{-# LANGUAGE BlockArguments #-}
{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE RecordWildCards #-}
{-# LANGUAGE TypeApplications #-}

module Main (main) where

import Data.Aeson
import qualified Data.Aeson as Aeson
import Data.Binary (Binary (..))
import qualified Data.ByteString as BS
import qualified Data.ByteString.Lazy as BL
import Data.Function
import Data.Functor (void)
import Data.Time.Calendar
import Data.Time.Clock
import qualified Data.Yaml as Yaml
import GHC.Generics (Generic)
import qualified GHC.IO.Encoding as Encoding
import Hakyll
import Hakyll.Core.Compiler.Internal
import Hakyll.Core.Provider
import System.FilePath.Posix

--------------------------------------------------------------------------------
-- Main
--------------------------------------------------------------------------------

main :: IO ()
main = do
  Encoding.setLocaleEncoding Encoding.utf8
  ctx <- mkContext
  hakyllWith
    defaultConfiguration
      { providerDirectory = "site"
      }
    do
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
        compile parseTestimonialCompiler

      create ["testimonials.json"] do
        route idRoute
        compile do
          testimonials <- loadAll @Testimonial "testimonials/*.yaml"
          item <- (makeItem . BL.unpack . encode . map itemBody) testimonials
          _ <- saveSnapshot "_final" item
          pure item

      -- index

      match "index.html" do
        route idRoute
        compile do
          testimonials <- loadAll @Testimonial "testimonials/*.yaml"
          let indexCtx =
                mconcat
                  [ listField "testimonials" testimonialContext (pure testimonials),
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

--------------------------------------------------------------------------------
-- Testimonial
--------------------------------------------------------------------------------

data Testimonial = Testimonial
  { companyName :: String,
    logoURL :: String,
    shortTestimonial :: String,
    companyURL :: String
  }
  deriving (Eq, Show, Generic)

instance Binary Testimonial where
  put Testimonial {..} = do
    put companyName
    put logoURL
    put shortTestimonial
    put companyURL

  get = Testimonial <$> get <*> get <*> get <*> get

instance Writable Testimonial where
  write path Item {..} =
    BL.writeFile path $ Aeson.encode itemBody

instance Aeson.FromJSON Testimonial

instance Aeson.ToJSON Testimonial

parseTestimonialM :: (MonadFail m) => BS.ByteString -> m Testimonial
parseTestimonialM body =
  case Yaml.decodeEither' body of
    Left err -> fail $ "failed to parse testimonial file: " <> show err
    Right parsed -> pure parsed

testimonialContext :: Context Testimonial
testimonialContext =
  mconcat
    [ field "companyName" (pure . companyName . itemBody),
      field "logoURL" (pure . logoURL . itemBody),
      field "shortTestimonial" (pure . shortTestimonial . itemBody),
      field "companyURL" (pure . companyURL . itemBody)
    ]

parseTestimonialCompiler :: Compiler (Item Testimonial)
parseTestimonialCompiler = do
  identifier <- getUnderlying
  provider <- compilerProvider <$> compilerAsk
  body <- unsafeCompiler $ BL.readFile (resourceFilePath provider identifier)
  testimonial <- parseTestimonialM (BL.toStrict body)
  makeItem testimonial
