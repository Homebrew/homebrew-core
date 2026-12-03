class Gup < Formula
  desc "Update binaries installed by go install"
  homepage "https://github.com/nao1215/gup"
  url "https://github.com/nao1215/gup/archive/refs/tags/v1.12.2.tar.gz"
  sha256 "55931754310b05f7437726d345c224aca6ab2f6fa2fe1630f6f3bcbaed19f300"
  license "Apache-2.0"
  head "https://github.com/nao1215/gup.git", branch: "main"

  bottle do
    manifest_sha256 "feae26d0ac27f42a8a8cf6ca472cbea4611d2c621b642ca9158d56e71a95bf89"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "aa8573c806b0f1e4984294d792adf249c871ec25421deea7e5de7bbbba5bd86c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f4f661082e60c498892fa0831a2f3112734136906daff62bc77996a0b75c6adf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "da247d339f7bb5dc6fa7fa07b5c9cb1c16a4919cdbd9b00d0654b58539a771f0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f881589df07401fc771ba50cc2185fc79b204b8211efc16837e764e2a21fa1fc"
    sha256 cellar: :any,                 x86_64_linux:      "1b21940ebf1df8a988abcf85695db1ef43cca4aa5c753ca2eb0a68798a11adfa"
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
