class Fish < Formula
  desc "User-friendly command-line shell for UNIX-like operating systems"
  homepage "https://fishshell.com"
  url "https://github.com/fish-shell/fish-shell/releases/download/4.10.0/fish-4.10.0.tar.xz"
  sha256 "bb9e3147840f6160f0e45c495981ae78409e699df1f99df81f93f0b408482e98"
  license "GPL-2.0-only"
  compatibility_version 1
  head "https://github.com/fish-shell/fish-shell.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "0b34415eb4ce01024c5f665bf2cf2dff5bd551c798f1f7b1e8a41f9e536fff5f"
    sha256 cellar: :any, arm64_golden_gate: "ebf6de9fef8e85f9c82a0192b1d7469e8640fba533dc88747e3862b532d20692"
    sha256 cellar: :any, arm64_tahoe:       "a94f0eebb36e461f51df37faafae759c92d77c052000a5427d89274c4780e95b"
    sha256 cellar: :any, arm64_sequoia:     "cb017c7a08654c926e0e02ae476707b022e8aea7b75eb74aee5c09109c3d9f74"
    sha256 cellar: :any, arm64_linux:       "76af18be107ebaeba8f1ea6c88346a2192ba7a3efcb680b2d492385e236f0d3e"
    sha256               x86_64_linux:      "5be03681629ead3628e1aef5c6c98147783eaa3e7de6b9be1136dfea912a314f"
  end

  depends_on "cmake" => :build
  depends_on "rust" => :build
  depends_on "sphinx-doc" => :build
  depends_on "pcre2"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Fish embeds its search paths in the executable.
    relative_share = (HOMEBREW_PREFIX/"share/fish").relative_path_from(bin)
    vendor = "(path normalize $__fish_bin_dir/#{relative_share})"
    args = %W[
      -DWITH_DOCS=ON
      -Dextra_functionsdir=#{vendor}/vendor_functions.d
      -Dextra_completionsdir=#{vendor}/vendor_completions.d
      -Dextra_confdir=#{vendor}/vendor_conf.d
    ]
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    (etc/"fish").mkpath
    (prefix/"etc").install_symlink etc/"fish"
    system "cmake", "--install", "build"
  end

  test do
    system bin/"fish", "-c", "echo"
    output = shell_output("#{bin}/fish -c 'set --show fish_function_path'")
    assert_match "#{HOMEBREW_PREFIX}/share/fish/vendor_functions.d", output
  end
end
