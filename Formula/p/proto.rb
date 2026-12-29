class Proto < Formula
  desc "Pluggable multi-language version manager"
  homepage "https://moonrepo.dev/proto"
  url "https://github.com/moonrepo/proto/archive/refs/tags/v0.65.3.tar.gz"
  sha256 "a8b848888abd1a0e644db728de917e9666996e47af9386b2acf18d39cfc04148"
  license "MIT"
  head "https://github.com/moonrepo/proto.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "dd105ac785849247606bf37c26b9a97955e6cc5329da63dbd4fe9542087c72ec"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b7c33968136524e3a1d8fa32ad7c5170d201e2fea623ed207e566e71af064c33"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "67e6b5523eeed4c9678be90b0abd070f4629819b25272d6309af410fa1450fa4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9a1747fd4c6f2e080012a08633a5c7cbc27e5def8e598e25505488dbad79321d"
    sha256 cellar: :any,                 arm64_linux:       "d017e4e2e8417b3efc0dc04f4cfafeb3dac5870b2b721c34402b26311e19188e"
    sha256 cellar: :any,                 x86_64_linux:      "3f1d4e6420cf7b91095d1145b991fd8a9705c9aa9a3dbea4827aab6a6b53e389"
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
