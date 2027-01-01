class Proto < Formula
  desc "Pluggable multi-language version manager"
  homepage "https://moonrepo.dev/proto"
  url "https://github.com/moonrepo/proto/archive/refs/tags/v0.66.0.tar.gz"
  sha256 "0da156d80de8242c1586394d4a5c17173439a8fc7ee05ba75dacd6656161a0bc"
  license "MIT"
  head "https://github.com/moonrepo/proto.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "05dc2e805ae4e60f3ba03958638df088c49b293f749de1f7956739b8678a37c4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "997b112e3cd1568162d3942241578f7a0249f79cce24403650ffe1883f307256"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6d6cc093a42f775fec33eb881be229f52459050fd5807f75af471508cde65cff"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7306a6b2fe85315dc470d0bb23c91dc5b105b611140dc9ae991a664a00b1dc75"
    sha256 cellar: :any,                 arm64_linux:       "d773719373ccbbce1cc572f320a83803e124e36b5f4a0d4f52d68cd1f5a3f78b"
    sha256 cellar: :any,                 x86_64_linux:      "b74eebcd30d3f27743d57bd8122b9c929f8d589579bdbc0d1dbf50b7f8a860ce"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "openssl@4"
    depends_on "xz"
  end

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["OPENSSL_DIR"] = dep("openssl").opt_prefix if OS.linux?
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
