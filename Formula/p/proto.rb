class Proto < Formula
  desc "Pluggable multi-language version manager"
  homepage "https://moonrepo.dev/proto"
  url "https://github.com/moonrepo/proto/archive/refs/tags/v0.65.1.tar.gz"
  sha256 "72627f73478b48d003f796e957d0022ac6e1f14b7a3df74cbd03d3a145265dd0"
  license "MIT"
  head "https://github.com/moonrepo/proto.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "4ead7bc0bd84e46fdba999fac5c3b39c45f4aff9fce9743b35d9bb328e1ac1cb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "33a345e667dcd63f1f4d198f37678f7353697e9b69366e26f3133eb4c3e112af"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d113e6d338bfd3afee365f2fa81d23b9d53f7b64a9f73c83da3045e6cb58bd6a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "406af6bd04bb3e9995376cc32cf46086fc4a4eca1cbe296eeae24bec668f9bc0"
    sha256 cellar: :any,                 arm64_linux:       "ba0b379aef507fadea85d6ce09286b171184d7d9305737d14ff44b55c16bf2aa"
    sha256 cellar: :any,                 x86_64_linux:      "a1da2e6bf1f2a5749901233a32404e42666ae0c54cacd18736d65bc9922a4416"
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
