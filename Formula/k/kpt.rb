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
    manifest_sha256 "9c0b59a1ea6c2cd6f53656f5cf55b5d619d592e0dc1ecc15ea6e0b476bdb73c4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "90bcbf92440da5a3d99e8c28dec9c9e3f83df9cbceac0ae0c358a92164e5c149"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "eb3dbb9b3bc622e40e9af0a82f42abb0486266833de06e815ea278227fb78340"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0cc8fa6ae26d697e411850b4b7a04ab3e4997b1dbf2e34eeb5dbf77e20b013e7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d62c308af8ad0bb9693ff55c2e1b812c36d85093bf53091dad5d4888f9e603d6"
    sha256 cellar: :any,                 x86_64_linux:      "08a91b7aa2370f88346f4cf5126b605ae744fceb6d88719992b553a53562e99b"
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
