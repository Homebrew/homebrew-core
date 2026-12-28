class FoxgloveCli < Formula
  desc "Foxglove command-line tool"
  homepage "https://github.com/foxglove/foxglove-cli"
  url "https://github.com/foxglove/foxglove-cli/archive/refs/tags/v2.3.0.tar.gz"
  sha256 "e2f732f5620886fed9fc829cdac8f5b62dfe7a17fd8ac23e00e6025c81c3980f"
  license "MIT"
  head "https://github.com/foxglove/foxglove-cli.git", branch: "main"

  bottle do
    manifest_sha256 "e82df30f91cc6cee0bcfa7207ebaf12cf062eb8ee604e861c7fe0bf19ec62a84"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ab4fbe98117c84d63a5e1f6e5161a808199be8455b357a3eb6ee47eb9b0fed39"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f1bb7488a8bf1dbb41e780d871ebeca5405263b0620f0b7aa62ef0557b16b496"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4eeee415d848bfb05fb4b4a7acde0a65e06add1939fca69cd13af88461b6d5a0"
    sha256 cellar: :any,                 arm64_linux:       "d282d20e804c858f9845d99e4c71b74ae445aa52f25bcba788502acaaa562c1b"
    sha256 cellar: :any,                 x86_64_linux:      "329eebec46700610cbd83ffb645ade602d1843494d8edd4e7c411e6f7eed2dd9"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    cd "rust" do
      system "cargo", "fetch", *std_cargo_fetch_args
    end
  end

  def install
    ENV["FOXGLOVE_VERSION"] = version.to_s
    cd "rust" do
      system "cargo", "install", *std_cargo_args
    end
    mv bin/"foxglove-rust", bin/"foxglove"
  end

  test do
    assert_match "Not signed in", shell_output("#{bin}/foxglove auth info 2>&1", 1)
    system bin/"foxglove", "auth", "configure-api-key", "--api-key", "foobar"
    assert_match "bearer_token: foobar", (testpath/".foxgloverc").read
    assert_match version.to_s, shell_output("#{bin}/foxglove version")
  end
end
