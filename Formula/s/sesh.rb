class Sesh < Formula
  desc "Smart session manager for the terminal"
  homepage "https://github.com/joshmedeski/sesh"
  url "https://github.com/joshmedeski/sesh/archive/refs/tags/v2.35.0.tar.gz"
  sha256 "d1d4850a07648a78f9fc844a052385e54499495e710eab358080139d89733fb6"
  license "MIT"
  head "https://github.com/joshmedeski/sesh.git", branch: "main"

  bottle do
    manifest_sha256 "366f4c4f6bfab57728246f43df64c4e039a099faf7530c7d906f22a40dbede67"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6abd8505346df016561fc907c0bfb349735a2b99b6c6198893850c3d85b94e5c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4044fee1ce3a4fbfc7e46fd0094ae011bd8894b353803947afffb534332cb053"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b3e18a69f3dfb1b280fdf8f277794fb02aa4dbcc96affec3e075b087d1434565"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c23047c5de17ed0b9f4f03d6771ad0de4f510d70906219c554838a237a074e6f"
    sha256 cellar: :any,                 x86_64_linux:      "097d505467fba649e836ad24d8e2b0695b96a9e36cb1dc3a9c3e992a41c5fd77"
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
