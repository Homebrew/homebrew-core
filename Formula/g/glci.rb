class Glci < Formula
  desc "Run GitLab CI/CD pipelines locally"
  homepage "https://gitlab.com/gitlab-org/ci-cd/runner-tools/glci"
  url "https://gitlab.com/gitlab-org/ci-cd/runner-tools/glci/-/archive/v0.9.0/glci-v0.9.0.tar.gz"
  sha256 "fc9a1637fa368e921d9dc32c133cbe1c9335406ab5be7b3e98dafd986cb43e05"
  license "MIT"
  head "https://gitlab.com/gitlab-org/ci-cd/runner-tools/glci.git", branch: "main"

  bottle do
    manifest_sha256 "44f6d00078fbeea5a615d03476a5828c2c9635b2998005bdd59f30fb255b837c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2f0f621c8de4075cf515f95083610104585901fd2666f19d2185c920c4b9caa2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2f0f621c8de4075cf515f95083610104585901fd2666f19d2185c920c4b9caa2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2f0f621c8de4075cf515f95083610104585901fd2666f19d2185c920c4b9caa2"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ad9cf46cd450abf5172158d11cb2b305d14dfa3f9ee733d64d840e8d45149e68"
    sha256 cellar: :any,                 x86_64_linux:      "c66c919c16454aa309439c4b765751d85b82a2121d77d55483294fd409c68620"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/glci"
    generate_completions_from_executable(bin/"glci", "completion")
  end

  def caveats
    <<~EOS
      glci requires a running container engine (Docker or Podman) to execute jobs.
    EOS
  end

  test do
    (testpath/".gitlab-ci.yml").write <<~YAML
      test-job:
        stage: test
        script:
          - echo hello
    YAML
    assert_match "test-job", shell_output("#{bin}/glci jobs")
    assert_match "test-job", shell_output("#{bin}/glci show --plain")
    assert_match "v#{version}", shell_output("#{bin}/glci version 2>&1")
  end
end
