class Cymbal < Formula
  desc "Language-agnostic code navigation CLI powered by tree-sitter"
  homepage "https://github.com/1broseidon/cymbal"
  url "https://github.com/1broseidon/cymbal/archive/refs/tags/v0.19.0.tar.gz"
  sha256 "d3bf0880501c07f5c08dfa8ba287e24c585816146ac330add534b756d9e90ebc"
  license "MIT"
  head "https://github.com/1broseidon/cymbal.git", branch: "main"

  bottle do
    manifest_sha256 "9b085dcc926c6478e28330477ebbdc14d914f850168f56fb95256b2088e7f719"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "caa23875bcfe5a229426783f8bfa944c0d539de4b187dbacb2901fb4635e1b46"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b9b225c45c94f6bc8e844fc34cde891526b21bf7dd05c8c99c8a6b0c21683780"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9be36e700b56fea9e6d9df7f5288439c6a4b38ec92ee4b328dc3d6a8c08a72f5"
    sha256 cellar: :any,                 arm64_linux:       "e3c942589d5c21986ec049b15d7e05cb6a9b60523098f06b431e6e8788697c4d"
    sha256 cellar: :any,                 x86_64_linux:      "5f9804f7ee8d36e2b061f28c8d5e2328e9456bcf0be0f7dcd43d816a999669d4"
  end

  depends_on "go" => :build

  uses_from_macos "sqlite"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1"
    ldflags = "-X github.com/1broseidon/cymbal/cmd.version=v#{version}"
    system "go", "build", *std_go_args(ldflags:, tags: %w[libsqlite3 sqlite_omit_load_extension])

    generate_completions_from_executable(bin/"cymbal", shell_parameter_format: :cobra)
  end

  test do
    ENV["CYMBAL_NO_UPDATE_NOTIFIER"] = "1"
    system "git", "init", "--quiet"
    (testpath/"main.go").write <<~GO
      package main

      func greet(name string) string {
        return "hello " + name
      }

      func main() {
        println(greet("brew"))
      }
    GO

    result = JSON.parse(shell_output("#{bin}/cymbal search greet --json")).fetch("results").first
    assert_equal "greet", result.fetch("name")
    assert_equal "function", result.fetch("kind")
    assert_match "hello", shell_output("#{bin}/cymbal search hello --text")
    assert_match version.to_s, shell_output("#{bin}/cymbal --version")
  end
end
