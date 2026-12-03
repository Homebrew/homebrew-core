class GitlabRunner < Formula
  desc "Official GitLab CI runner"
  homepage "https://gitlab.com/gitlab-org/gitlab-runner"
  url "https://gitlab.com/gitlab-org/gitlab-runner.git",
      tag:      "v19.6.2",
      revision: "ea3e7b9e312160a50e1df27eb9449575d738b63d"
  license "MIT"
  head "https://gitlab.com/gitlab-org/gitlab-runner.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "a350da19f9a357f11d3dda517e70b561eece2dc486cfa606bcd6bcd4cddca7b6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fe8d87cf69648c4f8b981f186ed769d435bbaf8dc3d602dc031092316826342d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "136b3a58b85b53cd2d35eb30e1e89d04bad6dea7b9d39a20dc1cd47e09464cea"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9b1cd0b4323794064eb3c1915426d39edb8f85ee80ee3e7fb6562a357e40ae70"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7c1c65f8a85ad6f71d4504f6ee35ce8bf8f4d577addbe1650415dbca4177092f"
    sha256 cellar: :any,                 x86_64_linux:      "c706dbc23ef46c0c33f3929814a1435873b1e25f47e28c921167c82a9c253b5d"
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
