class Gup < Formula
  desc "Update binaries installed by go install"
  homepage "https://github.com/nao1215/gup"
  url "https://github.com/nao1215/gup/archive/refs/tags/v1.12.0.tar.gz"
  sha256 "f3790326e4f667938b2d9575ecd7ac4944dbc11d1684b4b5b41cc2216195c0bd"
  license "Apache-2.0"
  head "https://github.com/nao1215/gup.git", branch: "main"

  bottle do
    manifest_sha256 "9d8f647c21995b70711aea072bbc3e2b5bf674a07150971e7038b35fae568f7c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3f4bb3c029bd72b4ace723a71cf617da21e2d3a18f6cdb58d356240627115dc7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "64b5605dd37c41770fcd9f407991aa1e15f6eeee7035e2ec42da20e700c03d41"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b536c0e34bcb2d4c70d0565f608b249c9284a730164bcfa6a37a955ce140ba9c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f8b4ae3a1a2ce43909b14f562b0dadfe459f6884001d2b3ee34dc233e51e4c09"
    sha256 cellar: :any,                 x86_64_linux:      "43c37ba41510bdf576ece7056872fdf9c92ac7ce2ff60919ae9642fb70dcc8a9"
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
