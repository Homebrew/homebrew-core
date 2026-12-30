class Gfold < Formula
  desc "Help keep track of your Git repositories, written in Rust"
  homepage "https://github.com/nickgerace/gfold"
  url "https://github.com/nickgerace/gfold/archive/refs/tags/2026.9.0.tar.gz"
  sha256 "d5bc582d8cd9c2f05097f6e7669f166ded64a0108373e75bbd864e3f6e63997b"
  license "Apache-2.0"
  revision 1
  head "https://github.com/nickgerace/gfold.git", branch: "main"

  livecheck do
    url :stable
    regex(/^(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "31efe0e3bd3d907841fde9470bbc561454514e9fe6c95df16086f59344a69d59"
    sha256 cellar: :any, arm64_golden_gate: "8a3e14c9eee4b2fa166c4d6aef2fa4546d1397c0127d1a9068588d12469c3f89"
    sha256 cellar: :any, arm64_tahoe:       "4311cbc7cc33274841d4af2ff6de5d72f9021193b16aaa74e0f7fae4568ee4f9"
    sha256 cellar: :any, arm64_sequoia:     "7b2c18b2dbad2f8e9084163514e7602e53f0b3ce34fa539967de480db8b1f6c0"
    sha256 cellar: :any, arm64_linux:       "fe9d445afb6f6f9a6e94b38d9dcab0a0d2d87cd0a162950565b3b9f9ff773b23"
    sha256 cellar: :any, x86_64_linux:      "304a578d9e55e84b9c4309da8baadd86702e84b73fb39068e7cee3bb9836d7f4"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "libgit2@1.9" # TODO: migrate to `libgit2`, https://github.com/nickgerace/gfold/pull/311

  on_linux do
    depends_on "zlib-ng-compat"
  end

  conflicts_with "coreutils", because: "both install `gfold` binaries"

  deny_network_access!

  def fetch
    system "cargo", "fetch", "--locked"
  end

  def install
    rm ".cargo/config.toml" # avoid using mold linker on Linux

    ENV["LIBGIT2_NO_VENDOR"] = "1"

    system "cargo", "install", *std_cargo_args
  end

  test do
    mkdir "test" do
      system "git", "init", "--initial-branch", "master"
      Pathname("README").write "Testing"
      system "git", "add", "README"
      system "git", "commit", "-m", "init"
    end

    assert_match "\e[0m\e[32mclean\e[0m (master)", shell_output("#{bin}/gfold #{testpath} 2>&1")
    assert_match "gfold #{version}", shell_output("#{bin}/gfold --version")

    # libgit2 linkage test to avoid using vendored one
    # https://github.com/Homebrew/homebrew-core/pull/125393#issuecomment-1465250076
    require "utils/linkage"
    library = dep("libgit2").opt_lib/shared_library("libgit2")
    assert Utils.binary_linked_to_library?(bin/"gfold", library),
           "No linkage with #{library.basename}! Cargo is likely using a vendored version."
  end
end
