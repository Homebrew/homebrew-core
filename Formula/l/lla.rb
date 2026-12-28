class Lla < Formula
  desc "High-performance, extensible alternative to ls"
  homepage "https://github.com/chaqchase/lla"
  url "https://github.com/chaqchase/lla/archive/refs/tags/v0.9.3.tar.gz"
  sha256 "2347660783f1d64068e7f1be7257173f5cd80e8a507d9db26fe9e907b9d39751"
  license "MIT"

  bottle do
    manifest_sha256 "83196f87c2d87db05ac3a34323a84187414cd15edf5fe149e0dd5da49ab84544"
    sha256 cellar: :any, arm64_golden_gate: "c31a9e1fd3e29cdb45147f9e1334be8bdfefcb440f6f4409cbbee8d5290ae7fb"
    sha256 cellar: :any, arm64_tahoe:       "d8222c6e299057a0c13649393ea15bec9a00eb05326842384fc2b3363400ad88"
    sha256 cellar: :any, arm64_sequoia:     "b9c831bc5a963315a04e9f197035480d7d7a7cf4b3ca3fcab789b0f10f803206"
    sha256 cellar: :any, arm64_linux:       "4e6534bcf89827bdd6cc0a2b01a80ca3b9204f812b86eb06a8d97a97f79d45d0"
    sha256 cellar: :any, x86_64_linux:      "644e961fb7e7139229f41e86c34d0333fabd157f7fc98bfea4bf06533129b8c6"
  end

  depends_on "protobuf" => :build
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
    assert_match "Config file: #{test_config}", output

    system bin/"lla"

    # test lla plugins
    system bin/"lla", "config", "--set", "plugins_dir", opt_lib

    system bin/"lla", "--enable-plugin", "git_status", "categorizer"
    system bin/"lla"

    assert_match "lla #{version}", shell_output("#{bin}/lla --version")
  end
end
