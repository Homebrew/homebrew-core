class Gup < Formula
  desc "Update binaries installed by go install"
  homepage "https://github.com/nao1215/gup"
  url "https://github.com/nao1215/gup/archive/refs/tags/v1.12.0.tar.gz"
  sha256 "f3790326e4f667938b2d9575ecd7ac4944dbc11d1684b4b5b41cc2216195c0bd"
  license "Apache-2.0"
  head "https://github.com/nao1215/gup.git", branch: "main"

  bottle do
    manifest_sha256 "dea61567f8dc0005b9545d5dbedc7e28bd99a7f28a4147754f7a910dda7b33b6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3bb7346617963eced4b29bceb0e1ee2649d1bded593668876f09e2b15599a8b6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d8ac2463aea1aec4bbf445890a23a2d857cd751fd3e6c53bd91de8c8de7c667e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "38bfb1e30cc65387bbe303f193f952a0e645e8e2b8a867c8103fd51e44c5d4df"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "132172b69df0c73e5dcfa7a25eac4c27e03bb197fc7766faa446a02ffe840b93"
    sha256 cellar: :any,                 x86_64_linux:      "3198a4cc61e77b3516809013b3ab0408af5f95379a41fe4ad2840789bd918ff1"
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
