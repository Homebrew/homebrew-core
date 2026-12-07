class DockerMachine < Formula
  desc "Create Docker hosts locally and on cloud providers"
  homepage "https://docs.gitlab.com/runner/executors/docker_machine.html"
  url "https://gitlab.com/gitlab-org/ci-cd/docker-machine/-/archive/v0.16.2-gitlab.69/docker-machine-v0.16.2-gitlab.69.tar.bz2"
  version "0.16.2-gitlab.69"
  sha256 "eb623f6b2264e61f781614a84c4463b1e5915407a7f49deadd61007f8f7c0da3"
  license "Apache-2.0"
  compatibility_version 1
  head "https://gitlab.com/gitlab-org/ci-cd/docker-machine.git", branch: "main"

  # Allow autobump to update formula until end-of-life
  livecheck do
    url :stable
  end

  bottle do
    manifest_sha256 "b015fdb2344be82019185f37aa1ad18fcd6acde4ecac44eddd3aadf339c41c21"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cbe17a276b81ade2fb0773c96d2131b6a4cf35b8033c829f2c39171a62470f46"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cbe17a276b81ade2fb0773c96d2131b6a4cf35b8033c829f2c39171a62470f46"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cbe17a276b81ade2fb0773c96d2131b6a4cf35b8033c829f2c39171a62470f46"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "47756dc59162fd15de8949a21074c3951a3aba95077d97c1b864938304a2fbc5"
    sha256 cellar: :any,                 x86_64_linux:      "bd7ec570194350230233e58e54819d1915fb0def7c76c73b30a06d09095a7595"
  end

  # After Docker ended support for original docker-machine[^1], we have used
  # GitLab-maintained fork. However, the fork is now officially deprecated[^2]
  # and scheduled for removal in GitLab 20.0 (May 2027)
  #
  # [^1]: https://docs.docker.com/retired/#docker-machine
  # [^2]: https://docs.gitlab.com/runner/executors/docker_machine/
  disable! date: "2027-06-30", because: :deprecated_upstream

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/docker-machine"

    bash_completion.install Dir["contrib/completion/bash/*.bash"]
    zsh_completion.install "contrib/completion/zsh/_docker-machine"
  end

  service do
    run [opt_bin/"docker-machine", "start", "default"]
    environment_variables PATH: std_service_path_env
    run_type :immediate
    working_dir HOMEBREW_PREFIX
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/docker-machine --version")
  end
end
