{-# LANGUAGE BlockArguments #-}
{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE RecordWildCards #-}

module AgdaWebsite.Testimonial
  ( Testimonial,
    context,
    compileTestimonial,
  )
where

import qualified Data.Aeson as Aeson
import Data.Binary (Binary (..))
import qualified Data.ByteString as BS
import qualified Data.ByteString.Lazy as BL
import qualified Data.Yaml as Yaml
import GHC.Generics (Generic)
import Hakyll
import Hakyll.Core.Compiler.Internal
import Hakyll.Core.Provider

-- | A testimonial.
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

parseTestimonial :: (MonadFail m) => BS.ByteString -> m Testimonial
parseTestimonial body =
  case Yaml.decodeEither' body of
    Left err -> fail $ "failed to parse testimonial file: " <> show err
    Right parsed -> pure parsed

context :: Context Testimonial
context =
  mconcat
    [ field "companyName" (pure . companyName . itemBody),
      field "logoURL" (pure . logoURL . itemBody),
      field "shortTestimonial" (pure . shortTestimonial . itemBody),
      field "companyURL" (pure . companyURL . itemBody)
    ]

-- | Compile a testimonial.
compileTestimonial :: Compiler (Item Testimonial)
compileTestimonial = do
  identifier <- getUnderlying
  provider <- compilerProvider <$> compilerAsk
  body <- unsafeCompiler $ BL.readFile (resourceFilePath provider identifier)
  testimonial <- parseTestimonial (BL.toStrict body)
  makeItem testimonial
