module Main (main) where

import qualified AgdaWebsite
import qualified GHC.IO.Encoding as Encoding
import Hakyll

--------------------------------------------------------------------------------
-- Main
--------------------------------------------------------------------------------

main :: IO ()
main = do
  Encoding.setLocaleEncoding Encoding.utf8
  ctx <- AgdaWebsite.createContext
  hakyllWith
    defaultConfiguration
      { providerDirectory = "site"
      }
    (AgdaWebsite.rules ctx)
