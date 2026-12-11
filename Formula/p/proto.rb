class Proto < Formula
  desc "Pluggable multi-language version manager"
  homepage "https://moonrepo.dev/proto"
  url "https://github.com/moonrepo/proto/archive/refs/tags/v0.65.0.tar.gz"
  sha256 "d1dfd8d311090166850e59fdbab08f53b39c0b240b860c490def639376863db4"
  license "MIT"
  head "https://github.com/moonrepo/proto.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "a074fbb5fae61d77ef523cd782658eb0ea4b4749082b1ed41b14eece98a97032"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "03042f2fbbb3f0c38a06d3e4136dc9132e7ff0e4bcfeadbca326e1113cc2dd4a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b4c1682064e1662200dbf2e5c1743499495ac05b48dcee56b36e6499185242ec"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "505cc61076d3dd4acf4c79a7ae3aa311669d02424161c69b4e99645d0f204624"
    sha256 cellar: :any,                 arm64_linux:       "b9fdd0109bf20ae2873c7bef2d92eb1af1611219bf66de46ed4ab849d90c8321"
    sha256 cellar: :any,                 x86_64_linux:      "6db515174b24716eea8a95d9112ef610cbd6fe4a601aa6ad176434916d89ae43"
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
