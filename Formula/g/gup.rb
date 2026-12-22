class Gup < Formula
  desc "Update binaries installed by go install"
  homepage "https://github.com/nao1215/gup"
  url "https://github.com/nao1215/gup/archive/refs/tags/v1.12.3.tar.gz"
  sha256 "152ca3392e94b50f82fa79a945da50048f37c00996d7931a4b58b2bd5289f7f4"
  license "Apache-2.0"
  head "https://github.com/nao1215/gup.git", branch: "main"

  bottle do
    manifest_sha256 "c956989a346eb9be9466880fde6617a077dcf38cdcb74582583991de259ca070"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4e6cc07d5d3b275729c8a1c9e6a281fa6533914632a74335c409bdda7a1dc630"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "68a7013068a2808961555cd42454bf1ac473b6db1223155eb9f02a82d09aff32"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "edf5350814261051d65aa073ae485b13d67a73c7b5a713eef8ee4e34e3dbeb49"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b95a020a9713259a45bb7a7b5d4014e1e8f75e9e05e4b2d1127512261c0f3129"
    sha256 cellar: :any,                 x86_64_linux:      "7e27caf810516d6d70db2da95f46cfa648fab06449010005bbebae5ca01ce95f"
  end

  depends_on "go"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/nao1215/gup/internal/cmdinfo.Version=v#{version}"
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"gup", shell_parameter_format: :cobra)

    ENV["MANPATH"] = man1.mkpath
    system bin/"gup", "man"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gup version")

    ENV["GOBIN"] = testpath/"bin"
    (testpath/"bin").mkpath

    (testpath/"hello").mkpath
    (testpath/"hello/go.mod").write <<~MOD
      module example.com/hello
      go 1.22
    MOD
    (testpath/"hello/main.go").write <<~GO
      package main
      import "fmt"
      func main() { fmt.Println("hello") }
    GO

    cd testpath/"hello" do
      system "go", "install", "."
    end

    assert_match "hello: example.com/hello", shell_output("#{bin}/gup list")
    system bin/"gup", "remove", "--force", "hello"
    refute_path_exists testpath/"bin/hello"
  end
end
