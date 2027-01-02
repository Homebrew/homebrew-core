class Distrobox < Formula
  desc "Use any Linux distribution inside your terminal"
  homepage "https://distrobox.it/"
  url "https://github.com/89luca89/distrobox/archive/refs/tags/2.0.1.tar.gz"
  sha256 "5ada51420b326985bc16f99a1f3c6bd887a03f20ba203d7cb12d9baca3b8dbff"
  license "GPL-3.0-only"
  head "https://github.com/89luca89/distrobox.git", branch: "main"

  bottle do
    manifest_sha256 "37acae3045f253ed7c9fec85715a6cb01add180433a3851aa0504a4e0d1368a7"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "c07f9b997e16148785073c95e904cfdc870d3607fc05ff6974b2a4889a43dc28"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "9148f9e9028e57e46612199398817b378f73ce6dfee7679419f2e92720e68e76"
  end

  depends_on "go" => :build
  depends_on :linux

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "make", "install", "PREFIX=#{prefix}", "VERSION=#{version}"
  end

  def caveats
    <<~EOS
      Distrobox requires one of podman or docker. Do
        brew install podman
      or consult the documentation for details.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/distrobox --version")

    # `distrobox` needs a container manager even for a dry run
    (testpath/"bin/podman").write <<~SH
      #!/bin/sh
      exit 1
    SH
    chmod 0755, testpath/"bin/podman"
    ENV.prepend_path "PATH", testpath/"bin"

    output = shell_output("#{opt_bin}/distrobox-create --dry-run --name brewtest --image alpine:latest")
    assert_match "podman create", output
    assert_match "#{opt_bin}/distrobox-export:/usr/bin/distrobox-export:ro", output
  end
end
