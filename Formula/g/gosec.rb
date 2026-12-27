class Gosec < Formula
  desc "Golang security checker"
  homepage "https://securego.io/"
  url "https://github.com/securego/gosec/archive/refs/tags/v2.31.0.tar.gz"
  sha256 "76d4ee34702b4ed7a26c834d0cbde7879d0c4e38403d37ac91d78a41ee45bb3b"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/securego/gosec.git", branch: "master"

  bottle do
    manifest_sha256 "827bcbc1bd817a306d6f874e199983ede66e0c6672f94d023a24e51c873033af"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0df1158613bd133622b29725d3d5d580de490e8048d0b2d1d4649a4af8ef79ac"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0df1158613bd133622b29725d3d5d580de490e8048d0b2d1d4649a4af8ef79ac"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0df1158613bd133622b29725d3d5d580de490e8048d0b2d1d4649a4af8ef79ac"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "598e6c5c9ca328540d607c7acfb6a171c9aa13da81f58b4e56182525eb54fb5b"
    sha256 cellar: :any,                 x86_64_linux:      "24c2bfcabd0ec83e22cf710e482002a2697248154d94563c965ce4d36d806f69"
  end

  depends_on "go"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.Version=#{version} -X main.GitTag= -X main.BuildDate=#{time.iso8601}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/gosec"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gosec --version")

    (testpath/"test.go").write <<~GO
      package main

      import "fmt"

      func main() {
          username := "admin"
          var password = "f62e5bcda4fae4f82370da0c6f20697b8f8447ef"

          fmt.Println("Doing something with: ", username, password)
      }
    GO

    output = shell_output("#{bin}/gosec ./...", 1)
    assert_match "G101 (CWE-798)", output
    assert_match "Issues : \e[1;31m1\e[0m", output
  end
end
