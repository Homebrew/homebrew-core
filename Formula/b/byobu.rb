class Byobu < Formula
  desc "Text-based window manager and terminal multiplexer"
  homepage "https://byobu.org"
  url "https://github.com/dustinkirkland/byobu/archive/refs/tags/7.25.tar.gz"
  sha256 "f85aa1c0ce395cc46ee27f4d966b1136fd9d0c770024751e7673dcb0e04a6a70"
  license "GPL-3.0-only"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "c977e34e31c2b14b815b7bc413038d156c7c91827f21431fb593d050c08c85f0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "743faaeee27d01f9a1136e7a849bd70fbd4eac11f3cd870e4b4c580eba98956b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "743faaeee27d01f9a1136e7a849bd70fbd4eac11f3cd870e4b4c580eba98956b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "743faaeee27d01f9a1136e7a849bd70fbd4eac11f3cd870e4b4c580eba98956b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3bcb38afad29aa27afbee6c307c28a2107aad16cf6c6e862de4f6e3cbd342275"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "3bcb38afad29aa27afbee6c307c28a2107aad16cf6c6e862de4f6e3cbd342275"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build

  depends_on "newt"
  depends_on "python@3.15"
  depends_on "tmux"

  on_macos do
    depends_on "coreutils"
    depends_on "gettext"
  end

  conflicts_with "ctail", because: "both install `ctail` binaries"

  deny_network_access!

  def install
    system "autoreconf", "--force", "--install", "--verbose"
    system "./configure", *std_configure_args
    system "make"
    ENV.deparallelize { system "make", "install" }

    lib.glob("byobu/include/*.py").each do |script|
      byobu_script = "byobu-#{script.basename(".py")}"

      libexec.install(bin/byobu_script)
      (bin/byobu_script).write_env_script(libexec/byobu_script, BYOBU_PYTHON: python3)
    end
  end

  test do
    # Keep the tmux socket out of the shared `/tmp`, where the sandbox blocks connecting to stale ones
    ENV["TMUX_TMPDIR"] = testpath

    system bin/"byobu-status"
    assert_match "open terminal failed", shell_output("#{bin}/byobu-select-session 2>&1", 1)
  end
end
