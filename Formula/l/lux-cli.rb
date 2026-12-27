class LuxCli < Formula
  desc "Luxurious package manager for Lua and Luau"
  homepage "https://lux.lumen-labs.org"
  url "https://github.com/lumen-oss/lux/archive/refs/tags/v0.55.11.tar.gz"
  sha256 "215a6d65c30b3b00fe062031fc62baa0b3d6c8b587957d83406c766e10ad3079"
  license "LGPL-3.0-or-later"
  head "https://github.com/lumen-oss/lux.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "03c72bedc665e2ba827d7c329818719f614fc820460884a31c6dc3c84a63f658"
    sha256 cellar: :any, arm64_golden_gate: "bbc898074a6055321761b2c431be94ddd085a3198418fbe6e548d22c3b39963c"
    sha256 cellar: :any, arm64_tahoe:       "be78a55feeba928c203fb81da0c8a31c281a216b829ec705d9f26dda1db2347e"
    sha256 cellar: :any, arm64_sequoia:     "64eabfa9c1225dd58a3b504ab5ca7f245c8db382f5268c224a6eaba752b15df6"
    sha256 cellar: :any, arm64_linux:       "bc00b8adb5b667cdb809b1249d899d137ff0ccfb872fefde45c72b11ead6c404"
    sha256 cellar: :any, x86_64_linux:      "3aad07040a2d28d53980745a3c58c5ca01d1b3c89eedb444dbce6a277bb8ffb6"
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
