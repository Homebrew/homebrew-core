class RekorCli < Formula
  desc "CLI for interacting with Rekor"
  homepage "https://docs.sigstore.dev/logging/overview/"
  url "https://github.com/sigstore/rekor/archive/refs/tags/v1.6.6.tar.gz"
  sha256 "6a4931034536de0a4e4a246e09fde55640e8fefec91e1faf64945ea6891c2794"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "4e9f79e8d9d0bb4a8475ef59b33968e3f8def96a73edfaec9bf781ee78d2ace6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "86e3656bd870324e9aa2a360f89be0f1a30735cc3438edad4458c8444d7574fd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "497c19572aa46dc336c016677ddc03a7a8e672112e92eb8fce80a34e08dabd93"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9a6eb29328e6e3fa97f07b3513ff5664fbcf67e42b4578007dd5c5a1a98a9769"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "21d3532ce87f37d8cb6cf0ab2f941348e1b7c5cfad3cdcf9c5a2648554b8f824"
    sha256 cellar: :any,                 x86_64_linux:      "5a945b55f11092f681866b71e12f8512ad436abf47b4ea8787987168d864ca05"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X sigs.k8s.io/release-utils/version.gitVersion=#{version}
      -X sigs.k8s.io/release-utils/version.gitCommit=#{tap.user}
      -X sigs.k8s.io/release-utils/version.gitTreeState=#{tap.user}
      -X sigs.k8s.io/release-utils/version.buildDate=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/rekor-cli"

    generate_completions_from_executable(bin/"rekor-cli", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rekor-cli version")

    url = "https://github.com/sigstore/rekor/releases/download/v#{version}/rekor-cli-darwin-arm64"
    output = shell_output("#{bin}/rekor-cli search --artifact #{url} 2>&1")
    assert_match "Found matching entries (listed by UUID):", output
  end
end
