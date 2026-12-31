class Karmadactl < Formula
  desc "CLI for Karmada control plane"
  homepage "https://karmada.io/"
  url "https://github.com/karmada-io/karmada/archive/refs/tags/v1.19.3.tar.gz"
  sha256 "24c82d531bd58e303b2bf2d79e49e390c50ebd4e3c7bea0964b7567e8acd96f0"
  license "Apache-2.0"
  head "https://github.com/karmada-io/karmada.git", branch: "master"

  bottle do
    manifest_sha256 "a00182c5e6dbb7abd526ca60c7b7b00c4c992f8af3277f6dd50f0b6f85defeb4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "014cfd896b928f211f31d587e69b1651744c44ab3892fb9473f14e07451320e3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "55bcf51c9ca73f250598fc79cf882a6a9a1b16020efa08eed67c5e92cac1fa4a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ad96670520a82bb131c01be9f2186ec5c0ae24b41828dd6c4ec583424d91c738"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2db70ce2c2c824e74d967f05696ab30fac84a742f76beefb7dfb65065cc8580b"
    sha256 cellar: :any,                 x86_64_linux:      "1329d38520d4038d7c8eaa516d26cc0b5d149d65d26e23b067cdb33b1e9b69dc"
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
