class LuxCli < Formula
  desc "Luxurious package manager for Lua and Luau"
  homepage "https://lux.lumen-labs.org"
  url "https://github.com/lumen-oss/lux/archive/refs/tags/v0.55.10.tar.gz"
  sha256 "6636da68d35b8d3b49757c1d63f7371533dbe3d0703e3295c07b06f8f831f435"
  license "LGPL-3.0-or-later"
  head "https://github.com/lumen-oss/lux.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "4b23824d6e0c4d8513bb1cbe72fa0c3fcafb1bd3c222fd947040f76d9369e7f8"
    sha256 cellar: :any, arm64_golden_gate: "9837f31e7873fb266af9880357704c8358adbdbbebf69bd4991b2bffa694af95"
    sha256 cellar: :any, arm64_tahoe:       "d5b8b672a3c1ac091e3d496d02041059bc2a3efbda5d12b5d3541c06281ecb09"
    sha256 cellar: :any, arm64_sequoia:     "12f78db73d8655516c7272ce871393e32cb31f92110b1e50f7d0789389cb5f36"
    sha256 cellar: :any, arm64_linux:       "9e329adcf396fc14167b6a3d9383b27bd011821f42f1a4b681cebfee48755e54"
    sha256 cellar: :any, x86_64_linux:      "e2fd0b6fc76018202976b83b58ddba84e7789b0b5794e4b7ff0b67fa071230ae"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "gpgme"
  depends_on "libgit2"
  depends_on "libgpg-error"
  depends_on "libssh2"
  depends_on "openssl@4"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Link against Homebrew's libraries instead of the vendored copies.
    ENV["LIBGIT2_NO_VENDOR"] = "1"
    ENV["LIBSSH2_SYS_USE_PKG_CONFIG"] = "1"
    ENV["OPENSSL_NO_VENDOR"] = "1"

    system "cargo", "install", *std_cargo_args(path: "lux-cli")

    generate_completions_from_executable(bin/"lx", "util", "completion")
    system bin/"lx", "util", "man", "--target-dir", man1
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/lx --version")

    (testpath/"unformatted.lua").write "local   x   =   {1,2,3}\nreturn x\n"
    system bin/"lx", "fmt", "--path", testpath/"unformatted.lua"
    assert_equal "local x = { 1, 2, 3 }\nreturn x\n", (testpath/"unformatted.lua").read

    require "utils/linkage"
    [
      formula_opt_lib("libgit2")/shared_library("libgit2"),
      formula_opt_lib("gpgme")/shared_library("libgpgme"),
      dep("openssl").opt_lib/shared_library("libssl"),
    ].each do |library|
      assert Utils.binary_linked_to_library?(bin/"lx", library),
             "No linkage with #{library.basename}! Cargo is likely using a vendored version."
    end
  end
end
