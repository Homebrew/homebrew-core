class LuxCli < Formula
  desc "Luxurious package manager for Lua and Luau"
  homepage "https://lux.lumen-labs.org"
  url "https://github.com/lumen-oss/lux/archive/refs/tags/v0.55.13.tar.gz"
  sha256 "3fdf1942608569fd2a872696051582f17181738eab5de4065514b5a261debc4b"
  license "LGPL-3.0-or-later"
  head "https://github.com/lumen-oss/lux.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "e94c1a147b5653422539b8a1c51714c9d6236ba1e83e220e19395eb4be110c87"
    sha256 cellar: :any, arm64_golden_gate: "a30c3d9b892eaed326d621bf1035ceab12fc6c0c9c8f17088cbe638cbe748016"
    sha256 cellar: :any, arm64_tahoe:       "aaa33e97a63733afcf268909ea67db0226c2a995ea394afaba7e5f0e9b5167bb"
    sha256 cellar: :any, arm64_sequoia:     "e5637636c5660f890f27fb3dde1b3878f2110fc1a50ee9f32e50f3bf16f2502a"
    sha256 cellar: :any, arm64_linux:       "25e0a84200126854e19a9c0003b4be37f24c4fc22ebdebbad4c038c367c65501"
    sha256 cellar: :any, x86_64_linux:      "cbcaacddb991305dac925fa8621ced355c667c190c78279be6627fd72c20484c"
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
      formula_opt_lib("gpgme")/shared_library("libgpgme"),
      dep("libgit2").opt_lib/shared_library("libgit2"),
      dep("openssl").opt_lib/shared_library("libssl"),
    ].each do |library|
      assert Utils.binary_linked_to_library?(bin/"lx", library),
             "No linkage with #{library.basename}! Cargo is likely using a vendored version."
    end
  end
end
