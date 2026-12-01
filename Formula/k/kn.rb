class Kn < Formula
  desc "Command-line interface for managing Knative Serving and Eventing resources"
  homepage "https://github.com/knative/client"
  url "https://github.com/knative/client.git",
      tag:      "knative-v1.24.1",
      revision: "1730e403d2a3607050602e8ac08eab4320eb93cd"
  license "Apache-2.0"
  head "https://github.com/knative/client.git", branch: "main"

  bottle do
    manifest_sha256 "fbdd831dea833685d1733dd8c30ddc896fb22061adaae9d9a9995839a181e4ac"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a21863e18867ae4bf54f042df5073a777a8b018c8afe0891273c6a3f81bb7af7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4a69b108aafe4b98092f4f5a9ddf193b082540514166537c403a2e28d5eec2a7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fd366ddce67d97f65f91f35b49de6130f89569b99cbcfd92df59a07553498b57"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d54930c72ac2259f9dfa486366593f19d476f4b3031abe92707536b272ad27f1"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "1ba92a92a1c8ef330876f458dfdf3eb2ac8ef8111833734a03340ade58d3586f"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = OS.mac? ? "1" : "0"

    ldflags = %W[
      -X knative.dev/client/pkg/commands/version.Version=v#{version}
      -X knative.dev/client/pkg/commands/version.GitRevision=#{Utils.git_head(length: 8)}
      -X knative.dev/client/pkg/commands/version.BuildDate=#{time.iso8601}
    ]

    system "go", "build", *std_go_args(ldflags:), "./cmd/kn"

    generate_completions_from_executable(bin/"kn", shell_parameter_format: :cobra)
  end

  test do
    system bin/"kn", "service", "create", "foo",
      "--namespace", "bar",
      "--image", "gcr.io/cloudrun/hello",
      "--target", "."

    yaml = File.read(testpath/"bar/ksvc/foo.yaml")
    assert_match("name: foo", yaml)
    assert_match("namespace: bar", yaml)
    assert_match("image: gcr.io/cloudrun/hello", yaml)

    version_output = shell_output("#{bin}/kn version")
    assert_match("Version:      v#{version}", version_output)
    assert_match("Build Date:   ", version_output)
    assert_match(/Git Revision: [a-f0-9]{8}/, version_output)
  end
end
