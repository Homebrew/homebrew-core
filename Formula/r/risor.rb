class Risor < Formula
  desc "Fast and flexible scripting for Go developers and DevOps"
  homepage "https://risor.io/"
  url "https://github.com/deepnoodle-ai/risor/archive/refs/tags/go/v3.0.0.tar.gz"
  sha256 "d8fdd899fd176bf9ad95475df547628af62aa34dc59406e74c3550fa2129eec4"
  license "Apache-2.0"
  head "https://github.com/deepnoodle-ai/risor.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "52b6755bd9d0ad67dab39cfb912475bfef0254e7608f1e37c590309314069d78"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9ac9a7f61b0cc2953d6e756938dd47f8b402b662306a766e4e970123a5d47715"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9ac9a7f61b0cc2953d6e756938dd47f8b402b662306a766e4e970123a5d47715"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9ac9a7f61b0cc2953d6e756938dd47f8b402b662306a766e4e970123a5d47715"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8516f6a6ea5fd9ff3535cabb43cbe1731a39d5f669a13997c6beab50ba5d4ce6"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "0c55038219de0ab8511b079cc6096679572f5ce35f8d65924e4fd9730a182f3e"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    cd "go/cmd/risor" do
      system "go", "mod", "download"
    end
  end

  def install
    cd "go/cmd/risor" do
      system "go", "build", *std_go_args
      generate_completions_from_executable(bin/"risor", shell_parameter_format: :cobra,
                                                        shells:                 [:bash, :zsh, :fish])
    end
  end

  test do
    output = pipe_output("#{bin}/risor", "len([1, 2, 3])", 0)
    assert_equal "3\n", output

    assert_match "_risor_completion", shell_output("#{bin}/risor completion bash")
    assert_match "unsupported shell: powershell",
                 shell_output("#{bin}/risor completion powershell 2>&1", 1)
  end
end
