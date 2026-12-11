class Dehydrated < Formula
  desc "LetsEncrypt/acme client implemented as a shell-script"
  homepage "https://dehydrated.io"
  url "https://github.com/dehydrated-io/dehydrated/archive/refs/tags/v0.7.2.tar.gz"
  sha256 "34d0e316dd86108cf302fddfe1c6d7b72c2fa98bed338ddd6c0155da2ec75a94"
  license "MIT"

  bottle do
    rebuild 1
    manifest_sha256 "c2ba28ce2b5c2d42eabb262fa3087d76275d262c094e4246c406d42a6740715c"
    sha256 cellar: :any_skip_relocation, all: "069a4a6c4658ce2051150ae2ee9245b5d40ceb175912ab8428ecd7e1a7519bcd"
  end

  deny_network_access!

  def install
    bin.install "dehydrated"
    man1.install "docs/man/dehydrated.1"

    # Build an `:all` bottle
    inreplace bin/"dehydrated", "/usr/local/etc/dehydrated", "#{HOMEBREW_PREFIX}/etc/dehydrated"
  end

  test do
    system bin/"dehydrated", "--help"
  end
end
