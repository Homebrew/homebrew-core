class Sesh < Formula
  desc "Smart session manager for the terminal"
  homepage "https://github.com/joshmedeski/sesh"
  url "https://github.com/joshmedeski/sesh/archive/refs/tags/v2.39.0.tar.gz"
  sha256 "15260da3baf58e78ad4399e48d9e73c364913a5308bb8a81a3d1186f811e6611"
  license "MIT"
  head "https://github.com/joshmedeski/sesh.git", branch: "main"

  bottle do
    manifest_sha256 "194572aa357cc1a4501965841315c400acdf2d1be85b83c2748d265cae208266"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9dc5ce4e810e48a901f9abf0a7053838f35229501bbaa2c6ed917a0e172e1a2d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9dc5ce4e810e48a901f9abf0a7053838f35229501bbaa2c6ed917a0e172e1a2d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9dc5ce4e810e48a901f9abf0a7053838f35229501bbaa2c6ed917a0e172e1a2d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ef7891e26afb31b9994b34f4d5cccf2fe8a3e85a0101f3c348d6b83e65bc3d29"
    sha256 cellar: :any,                 x86_64_linux:      "7d14091160a3ef5e69316b284719c96822b2769c23c95bdf459b953e828e9d66"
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
