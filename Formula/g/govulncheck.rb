class Govulncheck < Formula
  desc "Database client and tools for the Go vulnerability database"
  homepage "https://github.com/golang/vuln"
  # git checkout needed for buildInfo support
  url "https://github.com/golang/vuln.git",
      tag:      "v1.11.0",
      revision: "039e9e7ff8de846d324f0c5d818718b35cb10194"
  license "BSD-3-Clause"
  revision 1
  compatibility_version 1
  head "https://github.com/golang/vuln.git", branch: "master"

  bottle do
    manifest_sha256 "a730a49495b6986fa343e7c913dceb9dddacbe735464b0904c8711858593f734"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "efca65d9aaa508dadae946680453dd60529436b3fab97043038c8f01ffeadb66"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "efca65d9aaa508dadae946680453dd60529436b3fab97043038c8f01ffeadb66"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "efca65d9aaa508dadae946680453dd60529436b3fab97043038c8f01ffeadb66"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "728861c42ab25d43ce60cefee99c856fd0dada3fae8b8d73d806b4ace6c70a32"
    sha256 cellar: :any,                 x86_64_linux:      "bdde14baf1843b45a02d48d885e58c6c20340d688e66d9952275add63222cba9"
  end

  depends_on "go" => [:build, :test]

  # `test do` block queries the Go vulnerability database
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/govulncheck"
  end

  test do
    assert_match "Scanner: govulncheck@v#{version}", shell_output("#{bin}/govulncheck --version")
    mkdir "brewtest" do
      system "go", "mod", "init", "brewtest"
      (testpath/"brewtest/main.go").write <<~GO
        package main

        func main() {}
      GO

      output = shell_output("#{bin}/govulncheck ./...")
      assert_match "No vulnerabilities found.", output
    end
  end
end
