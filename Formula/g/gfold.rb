class Gfold < Formula
  desc "Help keep track of your Git repositories, written in Rust"
  homepage "https://github.com/nickgerace/gfold"
  url "https://github.com/nickgerace/gfold/archive/refs/tags/2026.12.1.tar.gz"
  sha256 "77dfa643499725595802e758ca36541e4f5ca2d63966926b3c70e62705ca8cdb"
  license "Apache-2.0"
  head "https://github.com/nickgerace/gfold.git", branch: "main"

  livecheck do
    url :stable
    regex(/^(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "18f637a827dbd12f0704d8f3c3625d4f20f494908e24de52773e7bf21ef0ffdf"
    sha256 cellar: :any, arm64_golden_gate: "4434007180c40353564ad090ddad98f055837d69556ce1f1cbcbda346e3959ac"
    sha256 cellar: :any, arm64_tahoe:       "af2f8f0aaf9554441ac61fdbb7cabaaaaba8a32d3a6577f86f76fb850d0b7506"
    sha256 cellar: :any, arm64_sequoia:     "e6a6837ad9c7fa023a1a93590f44b3ca156bb22af15d693fcd83cf998088c2ce"
    sha256 cellar: :any, arm64_linux:       "d01b110221d8b1d25f2f1761e088c2f78e8acf01f3064827f6f8bfd61dda75d2"
    sha256 cellar: :any, x86_64_linux:      "a026c326a0f6a1a56eeb9831d35e858ea8f0fcf80b1d07f882a738d35e376af1"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "libgit2"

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

    system "cargo", "install", *std_cargo_args(path: "gfold")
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
