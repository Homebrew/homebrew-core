class Sesh < Formula
  desc "Smart session manager for the terminal"
  homepage "https://github.com/joshmedeski/sesh"
  url "https://github.com/joshmedeski/sesh/archive/refs/tags/v2.40.0.tar.gz"
  sha256 "7b4f8a4def63c2231cc0a192c1e0f8aa31241750992fa7bc7f7bc45a973580e0"
  license "MIT"
  head "https://github.com/joshmedeski/sesh.git", branch: "main"

  bottle do
    manifest_sha256 "0efcba6be30e929166195aa05643b979e3b029745987fa50bd7c061b656d70d8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bf4317c0d6ddf9641b75e019a5b0d345873f08d7fff92de4c810c613ca7f83e0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bf4317c0d6ddf9641b75e019a5b0d345873f08d7fff92de4c810c613ca7f83e0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bf4317c0d6ddf9641b75e019a5b0d345873f08d7fff92de4c810c613ca7f83e0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e918341b41e4719bc4352a19b3a0d4981e1301a3138738e39c8374621dbe79a7"
    sha256 cellar: :any,                 x86_64_linux:      "9ada4a98b2ac2fa550ef175bed3fd70bf44d489b64e8c280cda6f8c921691840"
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
