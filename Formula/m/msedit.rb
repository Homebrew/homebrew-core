class Msedit < Formula
  desc "Simple text editor with clickable interface"
  homepage "https://github.com/microsoft/edit"
  url "https://github.com/microsoft/edit/archive/refs/tags/v2.1.0.tar.gz"
  sha256 "fc67be6f84c0fbc864610195ed8c96f806cc47836edfd0e1205a743fc7ecbd3c"
  license "MIT"

  bottle do
    manifest_sha256 "cd0f151b9d6d1c63adeee0d76f819765256cbe806dd0046e345093c6c68a274a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "aa5cdeb75f1855135b7786bbc9955137f7aa311987990f4688396492af35d43d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0534a1a5d8a0fbbc49e781aae9de53e21bb48a6e897686f2c219bbbe136580fb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "705e8bf9ffccb872265aa844cff4a3eefa80e20ec6970eb5ec9f142dbf0b1d93"
    sha256 cellar: :any,                 arm64_linux:       "65c1b8aa771b98fe1743e8a4d2cd7ef9909193895d0b92734f1862118c8783c7"
    sha256 cellar: :any,                 x86_64_linux:      "8c2ae62b3eb9e253f3655e76478bd6572ec0f3d265a4af0061ab04ba8fffc6cc"
  end

  depends_on "rust" => :build

  on_linux do
    depends_on "pkgconf" => :build
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["RUSTC_BOOTSTRAP"] = "1"
    system "cargo", "install", *std_cargo_args(path: "crates/edit")
  end

  test do
    output_log = testpath/"output.log"
    pid = if OS.mac?
      spawn bin/"edit", "--version", [:out, :err] => output_log.to_s
    else
      require "pty"
      PTY.spawn("#{bin}/edit --version > #{output_log}").last
    end

    sleep 1
    assert_match version.to_s, output_log.read
  ensure
    Process.kill("TERM", pid)
    Process.wait(pid)
  end
end
