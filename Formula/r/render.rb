class Render < Formula
  desc "Command-line interface for Render"
  homepage "https://render.com/docs/cli"
  url "https://github.com/render-oss/cli/archive/refs/tags/v2.46.1.tar.gz"
  sha256 "3b1c92b8c1860e76b3b787970c646c287eedc01fdddaba5f677b6d1b9afeb654"
  license "Apache-2.0"
  head "https://github.com/render-oss/cli.git", branch: "main"

  bottle do
    manifest_sha256 "ae023f7303e8b07601e58e79d33619232e333bd531e4d2dc4e4baa4ce5edf0c2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d20aa9320b44e2a234d2a760b7878a1cfdac55979c1e69bc42749e1ea085dfac"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d20aa9320b44e2a234d2a760b7878a1cfdac55979c1e69bc42749e1ea085dfac"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d20aa9320b44e2a234d2a760b7878a1cfdac55979c1e69bc42749e1ea085dfac"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4aa78a07d2dc532ac8e9a73aecb34ea4b81162d20de04c04929173cf6f3898e5"
    sha256 cellar: :any,                 x86_64_linux:      "383ddc50b2fc6604e6c87faffa348a3add348d7b4ea7833bcb274a944be16803"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[-X github.com/render-oss/cli/pkg/cfg.Version=#{version}]
    system "go", "build", *std_go_args(ldflags:)
    generate_completions_from_executable(bin/"render", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/render --version")

    output = shell_output("#{bin}/render services -o json 2>&1", 1)
    assert_match "Error: no workspace set. Use `render workspace set` to set a workspace", output
  end
end
