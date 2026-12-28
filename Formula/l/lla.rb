class Lla < Formula
  desc "High-performance, extensible alternative to ls"
  homepage "https://github.com/chaqchase/lla"
  url "https://github.com/chaqchase/lla/archive/refs/tags/v0.9.4.tar.gz"
  sha256 "8eba7d654a04effc6bd47b809047f7153e2d428d7f800812f30b6cad8fa6ce09"
  license "MIT"

  bottle do
    manifest_sha256 "a8756907d93f9938b01eb2111f8d0f5881d08c193e6af056ab998b8b170bb573"
    sha256 cellar: :any, arm64_golden_gate: "ff873f74fe82ee8bf70445c8115647226d320cf50b460fbb10e4209a3b110500"
    sha256 cellar: :any, arm64_tahoe:       "91a05d2983fb31ac4f93ce897b32779cdafe3fe1618a0bc83a13d516283f6805"
    sha256 cellar: :any, arm64_sequoia:     "82d9daba44a8b6b6e2d91cd118b3300875750add8f849cdf446e1b5c6597d84c"
    sha256 cellar: :any, arm64_linux:       "391c087ecd982d201b2ee19ab30db6224995cd6a862e09ca480821857c324782"
    sha256 cellar: :any, x86_64_linux:      "8786e5dc156d01e465ea731d7f6228875b3b9c7dbfc1578b8bdd3c421c12deec"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "lla")

    generate_completions_from_executable(bin/"lla", "completion")

    (buildpath/"plugins").each_child do |plugin|
      next unless plugin.directory?

      plugin_path = plugin/"Cargo.toml"
      next unless plugin_path.exist?

      system "cargo", "build", "--jobs", ENV.make_jobs.to_s,
                               "--locked", "--lib", "--release",
                               "--manifest-path=#{plugin_path}"
    end
    lib.install Dir["target/release/*.{dylib,so}"]
  end

  def caveats
    <<~EOS
      The Lla plugins have been installed in the following directory:
        #{opt_lib}
    EOS
  end

  test do
    test_config = testpath/".config/lla/config.toml"

    system bin/"lla", "init", "--default"

    output = shell_output("#{bin}/lla config")
    assert_match test_config.to_s, output

    system bin/"lla"

    # test lla plugins
    system bin/"lla", "config", "--set", "plugins_dir", opt_lib

    system bin/"lla", "--enable-plugin", "git_status", "--enable-plugin", "categorizer"

    assert_match "lla #{version}", shell_output("#{bin}/lla --version")
  end
end
