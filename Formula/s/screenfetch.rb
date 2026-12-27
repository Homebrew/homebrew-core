class Screenfetch < Formula
  desc "Generate ASCII art with terminal, shell, and OS info"
  homepage "https://github.com/KittyKatt/screenFetch"
  url "https://github.com/KittyKatt/screenFetch/archive/refs/tags/v3.9.9.tar.gz"
  sha256 "65ba578442a5b65c963417e18a78023a30c2c13a524e6e548809256798b9fb84"
  license "GPL-3.0-or-later"
  head "https://github.com/KittyKatt/screenFetch.git", branch: "master"

  bottle do
    rebuild 1
    manifest_sha256 "584c0f8c5bbe83342f583e1fe264c1365a79a371cc9111eddef9d55450a40362"
    sha256 cellar: :any_skip_relocation, all: "a0f8ca4736f56a8bdb2a461e6c515cdcec768d323b095caa2474379dccb56ebe"
  end

  # `screenfetch` contains references to `/usr/local` that
  # are erroneously relocated in non-default prefixes.
  pour_bottle? only_if: :default_prefix

  deny_network_access!

  def install
    # Build an `:all` bottle
    inreplace "screenfetch-dev", "/opt/homebrew", HOMEBREW_PREFIX

    bin.install "screenfetch-dev" => "screenfetch"
    man1.install "screenfetch.1"
  end

  test do
    system bin/"screenfetch"
  end
end
