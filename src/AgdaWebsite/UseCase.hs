{-# LANGUAGE BlockArguments #-}
{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE RecordWildCards #-}

module AgdaWebsite.UseCase where

import qualified Data.Aeson as Aeson
import Data.Binary (Binary (..))
import qualified Data.ByteString as BS
import qualified Data.ByteString.Lazy as BL
import qualified Data.Yaml as Yaml
import GHC.Generics (Generic)
import Hakyll
import Hakyll.Core.Compiler.Internal
import Hakyll.Core.Provider

-- -- context :: Context _
-- context =
--   mconcat
--     [ field "name" (pure . useCaseName . _)
--     ]
