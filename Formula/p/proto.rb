class Proto < Formula
  desc "Pluggable multi-language version manager"
  homepage "https://moonrepo.dev/proto"
  url "https://github.com/moonrepo/proto/archive/refs/tags/v0.64.2.tar.gz"
  sha256 "1a10ca064995bcd7850c29dbb4d985e1ccbbfa7f8d8dc49f32aae4c046cd2291"
  license "MIT"
  head "https://github.com/moonrepo/proto.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "decb49606e1ee185e3d4beb100440d490598060a1e22905686596f2d63789aa8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ab147ba5ed17bc8be5479ab47ee98224de1c36debbffd9f7b1a7f784371a52fe"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0181bc1abd3861deec1052d9fdc612af5917418f8b73db5fcb5ffdc5d9002cc5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3ad5c43f7ef0f7be77f93ab8d7f4fd2c33cceca29947f2f2425552e6a0a6ebfb"
    sha256 cellar: :any,                 arm64_linux:       "3e5056550c6bc733fc1fbf3d374d7ba402de52e0db15dec992c18ca1ba70cc30"
    sha256 cellar: :any,                 x86_64_linux:      "c8ad6532530daedfeb9148d8c32b696a220ae36ae038b86e172d4d5d517c112e"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  uses_from_macos "bzip2"

  on_linux do
    depends_on "openssl@4"
    depends_on "xz"
  end

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["OPENSSL_DIR"] = formula_opt_prefix(dep("openssl").name) if OS.linux?
    system "cargo", "install", *std_cargo_args(path: "crates/cli")
    generate_completions_from_executable(bin/"proto", "completions", "--shell")

    bin.each_child do |f|
      basename = f.basename

      # shimming proto-shim would break any shims proto itself creates,
      # it luckily works fine without PROTO_LOOKUP_DIR
      next if basename.to_s == "proto-shim"

      (libexec/"bin").install f
      # PROTO_LOOKUP_DIR is necessary for proto to find its proto-shim binary
      (bin/basename).write_env_script libexec/"bin"/basename, PROTO_LOOKUP_DIR: opt_prefix/"bin"
    end
  end

  def caveats
    <<~EOS
      To finish the installation, run:
        proto setup
    EOS
  end

  test do
    node_version = "24.15.0"
    system bin/"proto", "install", "node", node_version
    node = shell_output("#{bin}/proto bin node").chomp
    assert_match node_version, shell_output("#{node} --version")

    (testpath/"test.js").write <<~JS
      console.log('hello');
    JS
    assert_equal "hello", shell_output("#{node} #{testpath}/test.js").chomp
  end
end
