class Cymbal < Formula
  desc "Language-agnostic code navigation CLI powered by tree-sitter"
  homepage "https://github.com/1broseidon/cymbal"
  url "https://github.com/1broseidon/cymbal/archive/refs/tags/v0.18.1.tar.gz"
  sha256 "255612a5539c4dfbb6b3357ad8e9387c3e0174afc3a783aa8b6382f2b01cdb17"
  license "MIT"
  head "https://github.com/1broseidon/cymbal.git", branch: "main"

  bottle do
    manifest_sha256 "67514b256bb28bbfdc6f660c788e60383aa57fa5db9c2ef94ea0540ba70d2b5d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "dd1a854c133a42973a183d5ec1698479dc4463ec2a461d25220f822e22b473a8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "96616468da05a1479ef73346ab54aa441ee8829adcd7c90c42948d9a1a3ed587"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "82b19e1b48f2a6d1cb8fe1e5b0ebf571a71a4a54f9830e98cc1265b6bf200416"
    sha256 cellar: :any,                 arm64_linux:       "c580b51341703688ec9ae24b42e55097cc7cbae12c5509616357cb227ca10d74"
    sha256 cellar: :any,                 x86_64_linux:      "547b9682917602d270ff88cd65f3d35600a16bdc0f4727acf5168bf87d9556a7"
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
