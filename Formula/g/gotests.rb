class Gotests < Formula
  desc "Automatically generate Go test boilerplate from your source code"
  homepage "https://github.com/cweill/gotests"
  url "https://github.com/cweill/gotests/archive/refs/tags/v1.10.1.tar.gz"
  sha256 "ba8a77103902a6272a39be1be261e730f78001083dd99a2b137e70a75d473f63"
  license "Apache-2.0"
  head "https://github.com/cweill/gotests.git", branch: "develop"

  bottle do
    manifest_sha256 "ff34d8f4131fd31e7ee0514ca38c75e29e691ad38bf811dbd54a944bdd749ae3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ec8c01c7e4bd60c257e4aa5f209d11f7dd0337b36b1a71d7c4378aceab98f963"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ec8c01c7e4bd60c257e4aa5f209d11f7dd0337b36b1a71d7c4378aceab98f963"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ec8c01c7e4bd60c257e4aa5f209d11f7dd0337b36b1a71d7c4378aceab98f963"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5fc0738e3300352b40d77d220459264a9bc530bc1e8a7ef06ab984352ed9c094"
    sha256 cellar: :any,                 x86_64_linux:      "984868e662908aca6b8054522eb6a8c7d67825a5ae56d2b73896d6a34b6c241f"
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
