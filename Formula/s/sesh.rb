class Sesh < Formula
  desc "Smart session manager for the terminal"
  homepage "https://github.com/joshmedeski/sesh"
  url "https://github.com/joshmedeski/sesh/archive/refs/tags/v2.37.0.tar.gz"
  sha256 "367b08aafabd4aee469f10c2d5bec7691736380ec5d665400c8f8fb05d721f54"
  license "MIT"
  head "https://github.com/joshmedeski/sesh.git", branch: "main"

  bottle do
    manifest_sha256 "2c49b2ae1a93ff4feda0609241b2bf2f8fd7b13476f7c1215449f8fb4c63b9ea"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f9ffea9a962ba1b0f6a1e4729d0a707fbb9509e846c8f2df83e4d7568fd319e3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2277e377b651d10da6114c4d231ab146bc721e2408f27e210589396a4d90dd67"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ba2ea231f7b3c8a60d76f1ae1d246cc5a1891056b10dd8d0df9026039d2343bc"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "cb3d136e8a03cf6d7fd304fd90caba3f2c41691109cdb839a9f2ddc300119003"
    sha256 cellar: :any,                 x86_64_linux:      "37990097b8c5e5d7e733a2c159b652c5b6a32d1657d5f81e2c458ba1f1a55ff5"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}")
    generate_completions_from_executable(bin/"sesh", shell_parameter_format: :cobra)
  end

  test do
    output = shell_output("#{bin}/sesh root 2>&1", 1)
    assert_match "No root found for session", output

    assert_match version.to_s, shell_output("#{bin}/sesh --version")
  end
end
