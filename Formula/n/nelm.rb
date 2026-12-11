class Nelm < Formula
  desc "Kubernetes deployment tool that manages and deploys Helm Charts"
  homepage "https://github.com/werf/nelm"
  # Check stable version at https://github.com/werf/nelm/blob/main/trdl_channels.yaml
  url "https://github.com/werf/nelm/archive/refs/tags/v2.4.0.tar.gz"
  sha256 "280c2bede831f8e60a3c512fcc98767031245c3c7e264733a7cb5deb3ac62fe6"
  license "Apache-2.0"
  head "https://github.com/werf/nelm.git", branch: "main"

  # Track the stable channel of official Nelm binaries. This accounts for the
  # delay between a https://github.com/werf/nelm/blob/main/trdl_channels.yaml
  # update and successful release:trdl-publish workflow run.
  livecheck do
    url "https://tuf.nelm.sh/targets/channels/#{version.major}/stable"
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "a25d6f143bf5b01154c50d186ebc88aebe628964acd5b5ebb34e38f1ac326a52"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "99f3be58191b7d5329a2da35c7efb5001ce782f05d5313222ca60d10fc7ef047"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "db4cd613801a10c49eb5b162d5f0a11b854f76c062a3a0cce3d57174111090c1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9c69ff0115c9edca5248008e6d94eb0a2851254ddc0818375df0aa59a3d5e44f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "59725e68147979b342e4eddd2b57165af2c2aa11f29ccaeda8d45df41b36e062"
    sha256 cellar: :any,                 x86_64_linux:      "518588b5a5a4425540ca893621efb6ad0303add9fa5babbf3af4d2e52c09125b"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[-X github.com/werf/nelm/v2/pkg/common.Version=#{version}]
    system "go", "build", *std_go_args(ldflags:), "./cmd/nelm"

    generate_completions_from_executable(bin/"nelm", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/nelm version")

    (testpath/"Chart.yaml").write <<~YAML
      apiVersion: v2
      name: mychart
      version: 1.0.0
      dependencies:
      - name: cert-manager
        version: 1.13.3
        repository: https://127.0.0.1
    YAML
    assert_match "Error: no cached repository", shell_output("#{bin}/nelm chart dependency download 2>&1", 1)
  end
end
