class Witr < Formula
  desc "Why is this running?"
  homepage "https://github.com/pranshuparmar/witr"
  url "https://github.com/pranshuparmar/witr/archive/refs/tags/v0.5.0.tar.gz"
  sha256 "cca75c768d15d535302ddfb7caaf2932a06f2a791718b0c126468844f9635ef5"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "e5a05ac90f1b3a4c79d6023a71c87f69a753eacca4c6acdcc5a5e50a04e75264"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1a9a48dc4930fc1c92aad1e40f0a1204b59783fd632519bbc20ba1358e81f829"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1a9a48dc4930fc1c92aad1e40f0a1204b59783fd632519bbc20ba1358e81f829"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1a9a48dc4930fc1c92aad1e40f0a1204b59783fd632519bbc20ba1358e81f829"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4f84a523a463634acf8e4aad5290d2ebf1550c381b55bccd405046767430cf42"
    sha256 cellar: :any,                 x86_64_linux:      "d67046931c73171f57874cd3164ef1d6f2c3c2ad1c5e42727a222f4bcaccac69"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version} -X main.commit=#{tap.user} -X main.buildDate=#{time.iso8601}"), "./cmd/witr"
    generate_completions_from_executable(bin/"witr", "completion")
    man1.install "docs/cli/witr.1"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/witr --version")
    assert_match "process 99999999 does not exist", shell_output("#{bin}/witr --pid 99999999 2>&1", 2)
  end
end
