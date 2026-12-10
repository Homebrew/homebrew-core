class Goimports < Formula
  desc "Go formatter that additionally inserts import statements"
  homepage "https://pkg.go.dev/golang.org/x/tools/cmd/goimports"
  url "https://github.com/golang/tools/archive/refs/tags/v0.54.0.tar.gz"
  sha256 "80dc8338045e949a871411cd6a782a7c1aded8cd564ec8e3105df4bcb5f6c43a"
  license "BSD-3-Clause"
  head "https://github.com/golang/tools.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "1aad7da23d86e1c322c04f770fa3420474cedc9587f301a31784799cceed4bcc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9a38350b0ca8aa0cce87f573f5b003f708562be3c68400930dfa154f2c5834b9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9a38350b0ca8aa0cce87f573f5b003f708562be3c68400930dfa154f2c5834b9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9a38350b0ca8aa0cce87f573f5b003f708562be3c68400930dfa154f2c5834b9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6c9d90a071be96b8909ea56d3711fca8e6888f5503fde503e00aa23b56ca07b1"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "394efcc15d1cc66d313b83931471717a240667148042221ea65e64e408d3208e"
  end

  depends_on "go"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    chdir "cmd/goimports" do
      system "go", "build", *std_go_args
    end
  end

  test do
    (testpath/"main.go").write <<~GO
      package main

      func main() {
        fmt.Println("hello")
      }
    GO

    assert_match(/\+import "fmt"/, shell_output("#{bin}/goimports -d #{testpath}/main.go"))
  end
end
