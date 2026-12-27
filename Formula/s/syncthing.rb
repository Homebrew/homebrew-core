class Syncthing < Formula
  desc "Open source continuous file synchronization application"
  homepage "https://syncthing.net/"
  url "https://github.com/syncthing/syncthing/archive/refs/tags/v2.2.0.tar.gz"
  sha256 "53366a604eb942cb2a5b327912a6b94d70f9e47503503fbc5b045de2b6d307cb"
  license "MPL-2.0"
  head "https://github.com/syncthing/syncthing.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "25bec5f4fd9158f285daeb96e5b80dc858f8c4fb2339637eff56126bf56322ed"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "dbc62ee5b9c4d3ecc8c3c1fb12d86ac15e8f81471b11481fa5128bb580f7cab7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "949160d7f9be523d1fd6002b24b6faf07bb212dfae2d6ceb47521d8507e0341a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "33d3bb6dec7e994830640317c4dcd876b4f6a92e845089e322fb5ff9fa4e46b0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "53d811b7925ad76b05cb602b3e737227be684617e2d8b297fe20d3f8aa31d298"
    sha256 cellar: :any,                 x86_64_linux:      "8590358a93b2e8048296df789dd6636f2b375e6cece0c455da52f616de418608"
  end

  depends_on "go" => :build

  # `test do` block binds local ports for config generation
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    build_version = build.head? ? "v0.0.0-#{version}" : "v#{version}"
    system "go", "run", "build.go", "--version", build_version, "--no-upgrade", "tar"
    bin.install "syncthing"

    man1.install Dir["man/*.1"]
    man5.install Dir["man/*.5"]
    man7.install Dir["man/*.7"]
  end

  service do
    run [opt_bin/"syncthing", "--no-browser", "--no-restart"]
    keep_alive true
    log_path var/"log/syncthing.log"
    error_log_path var/"log/syncthing.log"
  end

  test do
    assert_match "syncthing v#{version} ", shell_output("#{bin}/syncthing version")
    system bin/"syncthing", "generate"
  end
end
