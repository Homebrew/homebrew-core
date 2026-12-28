class DockerMachine < Formula
  desc "Create Docker hosts locally and on cloud providers"
  homepage "https://docs.gitlab.com/runner/executors/docker_machine.html"
  url "https://gitlab.com/gitlab-org/ci-cd/docker-machine/-/archive/v0.16.2-gitlab.72/docker-machine-v0.16.2-gitlab.72.tar.bz2"
  version "0.16.2-gitlab.72"
  sha256 "4b7c66e6f4933481b6e58e8277402aa5d24826a8c786065e403c1a44907962ed"
  license "Apache-2.0"
  compatibility_version 1
  head "https://gitlab.com/gitlab-org/ci-cd/docker-machine.git", branch: "main"

  # Allow autobump to update formula until end-of-life
  livecheck do
    url :stable
  end

  bottle do
    manifest_sha256 "7dc2f69a8511545b75981ecf2862174f78a5d90140a35a0ef9136d0cd3aa61e7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "62e3b57d6b2ae65ab4b2f7c5aab1587f521a989a785ad98b284ee0672a3158cb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "62e3b57d6b2ae65ab4b2f7c5aab1587f521a989a785ad98b284ee0672a3158cb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "62e3b57d6b2ae65ab4b2f7c5aab1587f521a989a785ad98b284ee0672a3158cb"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "dd41e9a02d3febaa4ece4457074ff12abe46e3d3ba839cae38b2cb5859ab6eac"
    sha256 cellar: :any,                 x86_64_linux:      "005d986737008be4dec97e5d1cfb5a514541bde92b5e61ae7e009b55bfafd16d"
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
