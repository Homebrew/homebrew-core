class Ucloud < Formula
  desc "Official tool for managing UCloud services"
  homepage "https://www.ucloud.cn"
  url "https://github.com/ucloud/ucloud-cli/archive/refs/tags/v0.3.11.tar.gz"
  sha256 "9dd905eeb073ae5724a97949ddf4efc3c4d77d8a5fc1df89812f6d5553582220"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "f6619ea7b57b914792124acdae4e56de5ebb809a986d52880ab12d72d5bbf7e2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1ac13e5d807d4b6bee7bb6c06efb3becf5edd019129f371a8a957cc45bb81ef0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1ac13e5d807d4b6bee7bb6c06efb3becf5edd019129f371a8a957cc45bb81ef0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1ac13e5d807d4b6bee7bb6c06efb3becf5edd019129f371a8a957cc45bb81ef0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e32e8613b47d4f1da14c0389f2c454b1597d34b781760954a52a5dc314dc34b2"
    sha256 cellar: :any,                 x86_64_linux:      "db3a597098412459e42590a7769a3a1afb07fe7dfd0eeadbe97e8d7e4c4f5637"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/ucloud/ucloud-cli/cmd/internal/version.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    system bin/"ucloud", "config", "--project-id", "org-test", "--profile", "default", "--active", "true"
    config_json = (testpath/".ucloud/config.json").read
    assert_match '"project_id":"org-test"', config_json
    assert_match version.to_s, shell_output("#{bin}/ucloud --version")
  end
end
