class Gotests < Formula
  desc "Automatically generate Go test boilerplate from your source code"
  homepage "https://github.com/cweill/gotests"
  url "https://github.com/cweill/gotests/archive/refs/tags/v1.10.2.tar.gz"
  sha256 "3ac0f77f8048c6c4bf7cd936cf0c8ebf637b12ac5a9259f02191568d5636d8e2"
  license "Apache-2.0"
  head "https://github.com/cweill/gotests.git", branch: "develop"

  bottle do
    manifest_sha256 "e1153ed788d7c950d1e521f491ffa92d663442b1ca9eb86c05a4c005d37d8f59"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "198a240909abe072ff073ff2fca286f939149f1139d21fe05bcfb48cca3d038b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "198a240909abe072ff073ff2fca286f939149f1139d21fe05bcfb48cca3d038b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "198a240909abe072ff073ff2fca286f939149f1139d21fe05bcfb48cca3d038b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "74713ec3230472a332c79d058df7496acfb6259869075261013146667f2e66fa"
    sha256 cellar: :any,                 x86_64_linux:      "1368cda26ffa979c646f6c907b043811c586bd1865517be10d145412883750d5"
  end

  depends_on "go" => [:build, :test]

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./gotests"
  end

  test do
    (testpath/"test.go").write <<~GO
      package main

      func add(x int, y int) int {
      	return x + y
      }
    GO
    expected = <<~GO
      Generated Test_add
      package main

      import "testing"

      func Test_add(t *testing.T) {
      	type args struct {
      		x int
      		y int
      	}
      	tests := []struct {
      		name string
      		args args
      		want int
      	}{
      		// TODO: Add test cases.
      	}
      	for _, tt := range tests {
      		t.Run(tt.name, func(t *testing.T) {
      			if got := add(tt.args.x, tt.args.y); got != tt.want {
      				t.Errorf("add() = %v, want %v", got, tt.want)
      			}
      		})
      	}
      }
    GO
    assert_equal expected, shell_output("#{bin}/gotests -all test.go")
  end
end
