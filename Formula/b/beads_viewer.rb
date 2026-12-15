class BeadsViewer < Formula
  desc "Terminal-based UI for the Beads issue tracker"
  homepage "https://github.com/Dicklesworthstone/beads_viewer"
  url "https://github.com/Dicklesworthstone/beads_viewer/archive/refs/tags/v0.30.0.tar.gz"
  sha256 "8d9d9c1a10e2f12cc91f229f6a9f32aeda9c29e2144ba3735b8a4ebd229dfb0f"
  license "MIT"

  bottle do
    manifest_sha256 "3f3235a280af3aaae166f882f39a9e0a38367ab4206d38cd50e608fd409f9e7a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ea9a3643eb6a865dc21c9d237ba687d1a7049318c989090b0c92ed0066e9a3a7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ea9a3643eb6a865dc21c9d237ba687d1a7049318c989090b0c92ed0066e9a3a7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ea9a3643eb6a865dc21c9d237ba687d1a7049318c989090b0c92ed0066e9a3a7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1f08a6b90aff5b17b3ba69cb2966a1ee741e10602c429e6685e06901f8b5c756"
    sha256 cellar: :any,                 x86_64_linux:      "60331895507396cabe366a51f160ecfd7161af0077c22c68b0b3075e239aa79c"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[-X github.com/Dicklesworthstone/beads_viewer/pkg/version.version=v#{version}]
    system "go", "build", *std_go_args(ldflags:, output: bin/"bv"), "./cmd/bv"
    generate_completions_from_executable(bin/"bv", shell_parameter_format: :cobra)
  end

  test do
    assert_match "v#{version}", shell_output("#{bin}/bv --version")

    # Test that it detects missing .beads directory.
    output = shell_output("#{bin}/bv --robot-insights 2>&1", 1)
    assert_match "failed to read beads directory", output
  end
end
