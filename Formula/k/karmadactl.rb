class Karmadactl < Formula
  desc "CLI for Karmada control plane"
  homepage "https://karmada.io/"
  url "https://github.com/karmada-io/karmada/archive/refs/tags/v1.19.3.tar.gz"
  sha256 "24c82d531bd58e303b2bf2d79e49e390c50ebd4e3c7bea0964b7567e8acd96f0"
  license "Apache-2.0"
  head "https://github.com/karmada-io/karmada.git", branch: "master"

  bottle do
    manifest_sha256 "dea7c7090cb077ea391fd3a8a35c35d619efc0632ea67813b838bb6cf424c207"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "747bd7664f5ca29b2ae6fe781d1fe9c0f0430da1db3b6cc5cefd3ddc3947a92e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a4299cdcb138cecfb841f15017c8c9e18e92c25abe5cf6be9433dbd6c9728629"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "53156591c9981babd87d4410f4cb1a27d49555b15c51b35a1013abb87a3ae8ae"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5e231d53e89ee178a0c83ebb370a0bb214425600c3bac2a7730dfd5aaac5af7d"
    sha256 cellar: :any,                 x86_64_linux:      "8625f54a49acfa0e9b4525c10c1752487f68fe36f74e3705bc0f427867525a50"
  end

  depends_on "go" => :build

  deny_network_access!

  def install
    ldflags = %W[
      -X github.com/karmada-io/karmada/pkg/version.gitVersion=#{version}
      -X github.com/karmada-io/karmada/pkg/version.gitCommit=
      -X github.com/karmada-io/karmada/pkg/version.gitTreeState=clean
      -X github.com/karmada-io/karmada/pkg/version.buildDate=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/karmadactl"

    generate_completions_from_executable(bin/"karmadactl", "completion")
  end

  test do
    output = shell_output("#{bin}/karmadactl init 2>&1", 1)
    assert_match "Missing or incomplete configuration info", output

    output = shell_output("#{bin}/karmadactl token list 2>&1", 1)
    assert_match "failed to list bootstrap tokens", output

    assert_match version.to_s, shell_output("#{bin}/karmadactl version")
  end
end
