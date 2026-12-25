class Distrobox < Formula
  desc "Use any Linux distribution inside your terminal"
  homepage "https://distrobox.it/"
  url "https://github.com/89luca89/distrobox/archive/refs/tags/2.0.0.tar.gz"
  sha256 "8961851ab75f760dd64486f474d192758922ba6087bc3abf57b6cc7e356fd75a"
  license "GPL-3.0-only"
  head "https://github.com/89luca89/distrobox.git", branch: "main"

  bottle do
    manifest_sha256 "442923a801883a4c55f2c1aa76f68adafd20d1d31be51ad0a609939bb22e4e8d"
    sha256 cellar: :any_skip_relocation, all: "47c1745517891cff236b37ed263c774b7a30c871946a32987065f3486c9b44ae"
  end

  depends_on "go" => :build
  depends_on :linux

  # Keep containers and desktop entries working after upgrades by not using the Cellar path.
  patch do
    url "https://github.com/89luca89/distrobox/commit/57c304de50a94638971c0474eb80581cd077823d.patch?full_index=1"
    sha256 "5f2ff3d7f772fd49b869d4982279d2c8a2f9e5f9a13ede3f769fae0fc66b284f"
    type :unofficial
    resolves "https://github.com/89luca89/distrobox/pull/2305"
  end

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
