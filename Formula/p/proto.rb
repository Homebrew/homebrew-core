class Proto < Formula
  desc "Pluggable multi-language version manager"
  homepage "https://moonrepo.dev/proto"
  url "https://github.com/moonrepo/proto/archive/refs/tags/v0.65.2.tar.gz"
  sha256 "feb76eea8e414743b5ece2cbe8c19ffc8b52dd592a018c91b5ea506cb4aec6c7"
  license "MIT"
  head "https://github.com/moonrepo/proto.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "adc943f92122dd90e087f196bd315806daec604b29bdf4597087ad7115064527"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b16ebfb7fa7951107b09aa6158992ffaede4f0960379ccd5d89d0d2f6b07d58f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5972990a18379597e5f654118776c28a9961a4f0645575333a4d699f5812157a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "32aa06a1e3bbe77bc00555f80c05ce084ea54c7e6a64bd4e4225bda931246d2e"
    sha256 cellar: :any,                 arm64_linux:       "8f6e3c81f229803b04bace1cf6a1369522383b32fd26cb3652b54d6d378333af"
    sha256 cellar: :any,                 x86_64_linux:      "da6322986993fc3ee102286fca91cc3080845df0937444d865cca9cdcda8cfd2"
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
