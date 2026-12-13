class RRig < Formula
  desc "R Installation Manager"
  homepage "https://github.com/r-lib/rig"
  url "https://github.com/r-lib/rig/archive/refs/tags/v0.12.0.tar.gz"
  sha256 "4b9b035e118b7dacda29553278a75e42184e0646570f9798505d66cfbf07f7c2"
  license "MIT"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "1ee6d8b4712d02305946f871de9791045d7e4dc473412a313387e523aecc7834"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9cf0ae162f7ad21613999d50fe53c2332ae6a0cdccb1317bc5282c75ec27348c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "463a8fba4134e12dfc91e171fa3b1f18903f7991684ba4e25f165653163042b1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5d01cb4549b75147b4c8c441ea27cb63c1eb481e81faf23f3c5ecd0d2aa40bea"
    sha256 cellar: :any,                 arm64_linux:       "2a326abab4e7e3948edcb753a0864be8229bb3ca226805ea0bf0dc2c8a1357ef"
    sha256 cellar: :any,                 x86_64_linux:      "5621f0fdf63cdddb7ae82868b0642df2da4bbf0908b5d7413488f9c115b5c818"
  end

  depends_on "rust" => :build

  conflicts_with "rig", because: "both install `rig` binary"

  # `build.rs` script for `rig` crate has a complicated logic for downloading resources at build-time
  # See https://github.com/r-lib/rig/blob/main/src/repos/allpackages_embed/generate.rs for more details
  # Allowing network access during `:build` phase to reduce maintenance burden for `:fetch` phase
  allow_network_access! :build

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rig --version")
    output = shell_output("#{bin}/rig default 2>&1", 1)
    assert_match "No default R version is set", output
  end
end
