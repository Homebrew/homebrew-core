class VirustotalCli < Formula
  desc "Command-line interface for VirusTotal"
  homepage "https://virustotal.github.io/vt-cli/"
  url "https://github.com/VirusTotal/vt-cli/archive/refs/tags/1.4.0.tar.gz"
  sha256 "bd56f13a506a40e1f6786f2c1f545e362c4b91da417b374b50e5561499996b3f"
  license "Apache-2.0"

  # Upstream creates releases that use a stable tag (e.g., `v1.2.3`) but are
  # labeled as "pre-release" on GitHub before the version is released, so it's
  # necessary to use the `GithubLatest` strategy.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "46e513e43b53cbbb40e6c5eceba7cae9b7fccc59b1e5cff79559fe879d590c74"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e42b8a1048e7ece62c49c14ae277295f077d3453dc27d9f1cf6f852d1f412f5e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e42b8a1048e7ece62c49c14ae277295f077d3453dc27d9f1cf6f852d1f412f5e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e42b8a1048e7ece62c49c14ae277295f077d3453dc27d9f1cf6f852d1f412f5e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c08764f73e0ec4b2c4f987164b6dd05077451d71e0c33934821e4e6f3d80c196"
    sha256 cellar: :any,                 x86_64_linux:      "3cfc217de4741c76bb4421a4bfe80c94b4532e7f6a49c10128b79c33f7d61500"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X cmd.Version=#{version}", output: bin/"vt"), "./vt"

    generate_completions_from_executable(bin/"vt", "completion")
  end

  test do
    output = shell_output("#{bin}/vt url #{homepage} 2>&1", 1)
    assert_match "Error: An API key is needed", output
  end
end
