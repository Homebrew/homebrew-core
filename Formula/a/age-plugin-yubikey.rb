class AgePluginYubikey < Formula
  desc "Plugin for encrypting files with age and PIV tokens such as YubiKeys"
  homepage "https://github.com/str4d/age-plugin-yubikey"
  url "https://github.com/str4d/age-plugin-yubikey/archive/refs/tags/v0.6.0.tar.gz"
  sha256 "728498438591e11be0b0906ea9bbcc533ad90c5b885ebf7445519d7c8b710657"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://github.com/str4d/age-plugin-yubikey.git", branch: "main"

  bottle do
    manifest_sha256 "9ddf000ec328519f239f1195f842779fce5610ae6af3fb5daa44cd26c4cd8b7d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fb54c18d07172a82f81bbe8314158422bb44a0f55345607f9a767a749e624d09"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5873b37c6ad7b2d4c53ff1d85ae74b68f861aaabdf357ff35d5e6e74afeaa646"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "91fc496d151a847fa0287300273b6f3b5dcaff315cf652c372dce16402cfb090"
    sha256 cellar: :any,                 arm64_linux:       "c8b6b527302042697bdcfc5d347e4a15516cef6581a0883350a51580c7293c55"
    sha256 cellar: :any,                 x86_64_linux:      "fda04d5c455f595e6d2bdc237707daca54882c3b5951bce9323da61ed06ca867"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  uses_from_macos "pcsc-lite"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    ENV["LANG"] = "en_US.UTF-8"
    assert_match "Let's get your YubiKey set up for age!",
      shell_output("#{bin}/age-plugin-yubikey 2>&1", 1)
  end
end
