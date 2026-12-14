class DockerMachine < Formula
  desc "Create Docker hosts locally and on cloud providers"
  homepage "https://docs.gitlab.com/runner/executors/docker_machine.html"
  url "https://gitlab.com/gitlab-org/ci-cd/docker-machine/-/archive/v0.16.2-gitlab.71/docker-machine-v0.16.2-gitlab.71.tar.bz2"
  version "0.16.2-gitlab.71"
  sha256 "b5c58c6585bf8a74bc9dab8e13260c7e53353bf771f7be52127b1ec432a29ba3"
  license "Apache-2.0"
  compatibility_version 1
  head "https://gitlab.com/gitlab-org/ci-cd/docker-machine.git", branch: "main"

  # Allow autobump to update formula until end-of-life
  livecheck do
    url :stable
  end

  bottle do
    manifest_sha256 "d9feb3ee1abf9c0d5232b38ca627cde1bd0a02a767c98bec42f3fd8cb106ae73"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "92fc59c1a4c21b0d7125e4c15fde550be94fac6cc7e2d45e27870b1c815c8996"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "92fc59c1a4c21b0d7125e4c15fde550be94fac6cc7e2d45e27870b1c815c8996"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "92fc59c1a4c21b0d7125e4c15fde550be94fac6cc7e2d45e27870b1c815c8996"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "273d7a87b046543adc220f2339626efc1361d1a6e86dcd9a4a534779a73c9bdd"
    sha256 cellar: :any,                 x86_64_linux:      "88b0b95424e93347db92de9efe63499b4fe23d8b69b6ae7e16afd874d508cdaa"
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
