class GitlabRunner < Formula
  desc "Official GitLab CI runner"
  homepage "https://gitlab.com/gitlab-org/gitlab-runner"
  url "https://gitlab.com/gitlab-org/gitlab-runner.git",
      tag:      "v19.7.0",
      revision: "9436a8e29771a01adc66d3c73ce1d4781aa3e036"
  license "MIT"
  head "https://gitlab.com/gitlab-org/gitlab-runner.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "0811c429124db1cfccc13c4ddb7804b3eb47315335a17f8aae52b0587a7afeec"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b52738a0b52ec1beaeea4bfef3d5799e827045f0abc10bb2bf15076a49799ec7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8f5b076f22ffde851e75530450e6d8f37b8bac8b6adcfc96ee7be721ad833714"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8f7068814d6b38d093ebf246eb39957327c4bd4f0884e501c23957a49c1c9d81"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1b14b453f1fef56ac59f2fb6a32b41501a1c07fccc35bec4eb0688f8c849de14"
    sha256 cellar: :any,                 x86_64_linux:      "0d77b6ed251e58dc3e932be2c6651b3e96d48fc691121fae6164887904ebfbf4"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    proj = "gitlab.com/gitlab-org/gitlab-runner"
    ldflags = %W[
      -X #{proj}/common.NAME=gitlab-runner
      -X #{proj}/common.VERSION=#{version}
      -X #{proj}/common.REVISION=#{Utils.git_short_head(length: 8)}
      -X #{proj}/common.BRANCH=#{version.major}-#{version.minor}-stable
      -X #{proj}/common.BUILT=#{time.strftime("%Y-%m-%dT%H:%M:%S%:z")}
    ]
    system "go", "build", *std_go_args(ldflags:)
  end

  service do
    run [opt_bin/"gitlab-runner", "run", "--syslog"]
    environment_variables PATH: std_service_path_env
    working_dir Dir.home
    keep_alive true
    macos_legacy_timers true
    process_type :interactive
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gitlab-runner --version")
  end
end
