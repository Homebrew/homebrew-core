class RRig < Formula
  desc "R Installation Manager"
  homepage "https://github.com/r-lib/rig"
  url "https://github.com/r-lib/rig/archive/refs/tags/v0.12.1.tar.gz"
  sha256 "e172c85dde5ea18c61430a42e7ba83f33ef7b62716703aebf0d03be5ff213ec5"
  license "MIT"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "cfabfd4bf1a06dba74f046bada2210dd3ef4c30eff0f2c3da75c8299ac34d2a4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1d25142bc0234ad85c276656341d21bab4f0aba978ecd14ee1e635ca2b4b2eb1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b8c6182645ab4ca8f649a73c0cef01cee59389aa827d3d30c3555811960bdf7d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "15dd34905eecf7af67a03a9c3535dc6b34cc76f1f99d35dc701f920e61e1b7f2"
    sha256 cellar: :any,                 arm64_linux:       "57f35c8f85d57f17d6a59768ada28bc7bf2bde8674c70b8ba7147b00676f2667"
    sha256 cellar: :any,                 x86_64_linux:      "70cfbdd7f808642dd859d7b36c2dc303fec297c81683ed71e12c01f130fdb8f1"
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
