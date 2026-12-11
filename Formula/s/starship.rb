class Starship < Formula
  desc "Cross-shell prompt for astronauts"
  homepage "https://starship.rs/"
  url "https://github.com/starship/starship/archive/refs/tags/v1.28.0.tar.gz"
  sha256 "e9446b85b4cccba158637bbd2b1106d80a85b129f5f3b86605993963174271be"
  license "ISC"
  head "https://github.com/starship/starship.git", branch: "main"

  bottle do
    manifest_sha256 "4969c0aa64278dd560a5accefe6d0d4a28b7538222753e107bbd92c89c607d91"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d47b9118a744a110c459b952cb76aeffc7184efa5e1bc17c910e1404ffda5802"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "447e41287fed1d45bae8af0e5d513ebcfa9820adbe986607339c547c23fd4c36"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d5875f711509c22bb05e8e0d7442036862580fd1f3c7eb9975319f101caf8750"
    sha256 cellar: :any,                 arm64_linux:       "06710180e96f34f561ee3787bb4d7dd24edb4bbcfc884c00049fa4c8d0ae57b6"
    sha256 cellar: :any,                 x86_64_linux:      "a47c9e8a353241a13a7c3af33e7f5a912a1ca637496a20f3b4804346c609f569"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "dbus"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"starship", "completions")
  end

  test do
    ENV["STARSHIP_CONFIG"] = ""
    assert_equal "[1;32m❯[0m ", shell_output("#{bin}/starship module character")
  end
end
