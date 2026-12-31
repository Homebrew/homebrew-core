class Karmadactl < Formula
  desc "CLI for Karmada control plane"
  homepage "https://karmada.io/"
  url "https://github.com/karmada-io/karmada/archive/refs/tags/v1.20.0.tar.gz"
  sha256 "1f4f52198972b89073c4e8d21678afb35b74fe49c28e185f6690e4c61351a99f"
  license "Apache-2.0"
  head "https://github.com/karmada-io/karmada.git", branch: "master"

  bottle do
    manifest_sha256 "72d65c01ff6a5d91c2a2fac2476b4fcda77289dd1be0f1050340f2d1aeccdb23"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "01fb10ace3d74f5ee7d90fef87e054df84349ee6fdd0cb8dd848416ceb3572e6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "41165bd254605eaec68d24070a09cf0ba237b9ed511d066f37b3ccaf26d2bcb7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f083fe48c64496eff447605709bf0a8e0f80d4446887b6f5880295020166e387"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "23f37496e2ae09d39f338a080a54e98cdc5ddcef98ecbc82f87b60c4bcca371c"
    sha256 cellar: :any,                 x86_64_linux:      "e4d441b6418b0f0320a2e4e1d8df641d09a120d511f838884101b9427e08579f"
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
