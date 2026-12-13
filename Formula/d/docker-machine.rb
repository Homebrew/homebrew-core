class DockerMachine < Formula
  desc "Create Docker hosts locally and on cloud providers"
  homepage "https://docs.gitlab.com/runner/executors/docker_machine.html"
  url "https://gitlab.com/gitlab-org/ci-cd/docker-machine/-/archive/v0.16.2-gitlab.70/docker-machine-v0.16.2-gitlab.70.tar.bz2"
  version "0.16.2-gitlab.70"
  sha256 "4729c5574c62d2b9023324dcd8483847e8ffe9f22407ea64e4cefa0250c9d479"
  license "Apache-2.0"
  compatibility_version 1
  head "https://gitlab.com/gitlab-org/ci-cd/docker-machine.git", branch: "main"

  # Allow autobump to update formula until end-of-life
  livecheck do
    url :stable
  end

  bottle do
    manifest_sha256 "6330aa3fadbde3304790c928ed01497c964e3409b85be9efc6d93dc3139eb99b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bba16ed4cd460e611c814fc3946ff5486ff5d5ab3e96e35587b2aa5b724d103e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bba16ed4cd460e611c814fc3946ff5486ff5d5ab3e96e35587b2aa5b724d103e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bba16ed4cd460e611c814fc3946ff5486ff5d5ab3e96e35587b2aa5b724d103e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "441e8af103a706def65b9e9345f433f593440eb9a82eca6bf57f7ee6fcf16c71"
    sha256 cellar: :any,                 x86_64_linux:      "e05758ac3b5943c17d2e7e56595b4e659679abb7be5e5ac15bf9666b6e880477"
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
