class Kpt < Formula
  desc "Toolchain for composing, customizing, and deploying Kubernetes packages"
  homepage "https://kpt.dev"
  url "https://github.com/kptdev/kpt/archive/refs/tags/v1.1.1.tar.gz"
  sha256 "6e56d06b4c6eef96e3d22b1d3169936014517115c0400497d0602c7cec599760"
  license "Apache-2.0"
  head "https://github.com/kptdev/kpt.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(:?\.\d+)+)$/i)
    # Cannot use `github_latest` here as this might be "API" release
    strategy :github_releases do |json, regex|
      json.map do |release|
        next if release["draft"] || release["prerelease"]

        # Skip `api/*` releases
        next if release["name"]&.match?(/^api/i)

        match = release["tag_name"]&.match(regex)
        next if match.blank?

        match[1]
      end
    end
  end

  bottle do
    manifest_sha256 "5dbcc93043bb5abeedd7d33814f2e111478f94fd936a6cc243ba36d69540167f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d217069cdee807aebc4ee36b31c3d6c50bf538fa04878b243b69fdadd31f6ba3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2798f6f950339d884533912cc766633f409bbd07bf453c830dc14aeee4365629"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e843c41e79f8f7ab55527c20cbde55e03e98fee550ab621f0d4ad74d450ed2ac"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "32554d41fe983b0fc3d3e02ab52519dfedd0f793fd506779d9c01cd79bce88cc"
    sha256 cellar: :any,                 x86_64_linux:      "e87b327dcbae60876460c5be91809241845bcd5974735e2955c7cd3e6cab1af9"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download", "-C", "cli"
  end

  def install
    ldflags = "-X main.version=#{version}"
    cd "cli" do
      system "go", "build", *std_go_args(ldflags:)
    end
    generate_completions_from_executable(bin/"kpt", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kpt version")

    (testpath/"pkg/Kptfile").write <<~YAML
      apiVersion: kpt.dev/v1
      kind: Kptfile
      metadata:
        name: example
    YAML
    (testpath/"pkg/deployment.yaml").write <<~YAML
      apiVersion: apps/v1
      kind: Deployment
      metadata:
        name: nginx
    YAML
    output = shell_output("#{bin}/kpt pkg tree #{testpath}/pkg")
    assert_match "Kptfile example", output
    assert_match "Deployment nginx", output
  end
end
