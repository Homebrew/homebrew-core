class Pyenv < Formula
  desc "Python version management"
  homepage "https://github.com/pyenv/pyenv"
  url "https://github.com/pyenv/pyenv/archive/refs/tags/v2.9.1.tar.gz"
  sha256 "aaf864123fb94b64913a71cf79e9e0e3a9cdd26a349ab1cbb5b6b0c4e5716e15"
  license "MIT"
  version_scheme 1
  compatibility_version 1
  head "https://github.com/pyenv/pyenv.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+(-\d+)?)$/i)
  end

  bottle do
    manifest_sha256 "e77864796bc69544edf737a6168d6a525f0d091655bd92788cb35f81a89f2fd6"
    sha256 cellar: :any, arm64_golden_gate: "7a72eb7ab07147bc3b83b3993e35c0bff8e2bbf19f8cd4e7a8d0f44413990b95"
    sha256 cellar: :any, arm64_tahoe:       "e67827db7a663347079b692b2ded89468d9731ac96630a7c000fea648dc389ca"
    sha256 cellar: :any, arm64_sequoia:     "c83253c2e7aa3c26aaaa40c0927903302295b8542738a5c3225aa8e0a6e27d7f"
    sha256 cellar: :any, arm64_linux:       "72a2664fbe841ab1fed1fb7da69e84be86f7bcea58b9f40cc6bda6164f53048e"
    sha256 cellar: :any, x86_64_linux:      "26394a5381a211887ccd40aa6943c80b43f4420a9d440b286114ac37e454b9cc"
  end

  depends_on "autoconf"
  depends_on "openssl@4"
  depends_on "pkgconf"
  depends_on "readline"

  uses_from_macos "python" => :test
  uses_from_macos "bzip2"
  uses_from_macos "libffi"
  uses_from_macos "ncurses"
  uses_from_macos "xz"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    inreplace "libexec/pyenv", "/usr/local", HOMEBREW_PREFIX
    inreplace "libexec/pyenv-rehash", "$(command -v pyenv)", opt_bin/"pyenv"
    inreplace "pyenv.d/rehash/source.bash", "$(command -v pyenv)", opt_bin/"pyenv"

    system "src/configure"
    system "make", "-C", "src"

    prefix.install Dir["*"]
    %w[pyenv-install pyenv-uninstall python-build].each do |cmd|
      bin.install_symlink "#{prefix}/plugins/python-build/bin/#{cmd}"
    end

    share.install prefix/"man"

    # Do not manually install shell completions. See:
    #   - https://github.com/pyenv/pyenv/issues/1056#issuecomment-356818337
    #   - https://github.com/Homebrew/homebrew-core/pull/22727
  end

  test do
    # Create a fake python version and executable.
    pyenv_root = Pathname(shell_output("#{bin}/pyenv root").strip)
    python_bin = pyenv_root/"versions/1.2.3/bin"
    foo_script = python_bin/"foo"
    foo_script.write "echo hello"
    chmod "+x", foo_script

    # Test versions.
    versions = shell_output("eval \"$(#{bin}/pyenv init --path)\" " \
                            "&& eval \"$(#{bin}/pyenv init -)\" " \
                            "&& #{bin}/pyenv versions").split("\n")
    assert_equal 2, versions.length
    assert_match(/\* system/, versions[0])
    assert_equal("  1.2.3", versions[1])

    # Test rehash.
    system bin/"pyenv", "rehash"
    refute_match "Cellar", (pyenv_root/"shims/foo").read
    assert_equal "hello", shell_output("eval \"$(#{bin}/pyenv init --path)\" " \
                                       "&& eval \"$(#{bin}/pyenv init -)\" " \
                                       "&& PYENV_VERSION='1.2.3' foo").chomp
  end
end
