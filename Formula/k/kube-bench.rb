class KubeBench < Formula
  desc "Checks Kubernetes deployment against security best practices (CIS Benchmark)"
  homepage "https://github.com/aquasecurity/kube-bench"
  url "https://github.com/aquasecurity/kube-bench/archive/refs/tags/v0.17.0.tar.gz"
  sha256 "491afb651b02df49f640e22259b648036d7da5998d19620f765b75f4f22d0741"
  license "Apache-2.0"
  head "https://github.com/aquasecurity/kube-bench.git", branch: "main"

  bottle do
    manifest_sha256 "be02bcb63d1943d888516e4d66ff9f67d54a01537dcb013fa59f975e5ae79497"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "30631c1b9e674a1f6af0895d906cb3028f7f4f6afc523e4c587419f99814000c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "30631c1b9e674a1f6af0895d906cb3028f7f4f6afc523e4c587419f99814000c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "30631c1b9e674a1f6af0895d906cb3028f7f4f6afc523e4c587419f99814000c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "db3ffde52ae62a029f356b402cfb22b5a38a9be71e34eeb28f098d72c4e97ca7"
    sha256 cellar: :any,                 x86_64_linux:      "8403c6d06b73ceb40c4d73efc3f0924bea79c4ffcdf044a03fd37c850abaa434"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X github.com/aquasecurity/kube-bench/cmd.KubeBenchVersion=#{version}")

    generate_completions_from_executable(bin/"kube-bench", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kube-bench version")

    output = shell_output("#{bin}/kube-bench run 2>&1", 1)
    assert_match "error: config file is missing 'version_mapping' section", output
  end
end
