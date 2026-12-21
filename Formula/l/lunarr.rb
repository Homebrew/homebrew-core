class Lunarr < Formula
  desc "Self-hosted media streaming server and Plex alternative for movies and TV"
  homepage "https://github.com/lunarr-app/lunarr-go"
  url "https://github.com/lunarr-app/lunarr-go/archive/refs/tags/v0.11.0.tar.gz"
  sha256 "e1d0317e8217d8a880e7b9eb340172dd6239854ca224bd845862e777ce6628c7"
  license "Apache-2.0"
  head "https://github.com/lunarr-app/lunarr-go.git", branch: "main"

  bottle do
    manifest_sha256 "43f9e5ced0005697fcb50c69a164336796b0837fb6e9a903ac8ab03b2e269330"
    sha256 cellar: :any, arm64_golden_gate: "06bed68be6afcec061f7fcdf800b2bc096369ff8c397476164a095116dddd649"
    sha256 cellar: :any, arm64_tahoe:       "23482bcf4d90f553b209c97b638b39a5265bfedf477bdb5178d930341652e64f"
    sha256 cellar: :any, arm64_sequoia:     "fdf2cdeafd2eea7ce0a31b39a9a6c1e066ab44654d19aa0a0d546fb42643f4de"
    sha256 cellar: :any, arm64_linux:       "ee12f9bd057eb4a643b85a63a6084d79097ffe402972b898d3486574ec195bd7"
    sha256 cellar: :any, x86_64_linux:      "8901ebe4cf41d4acf10bf629da5036fb69301e0c2df1f37d8c56474134100f71"
  end

  depends_on "bun" => :build
  depends_on "ffmpeg"
  depends_on "node"

  # Test starts a localhost server that binds to a free port
  allow_network_access! :test

  def fetch
    system "bun", "install", "--frozen-lockfile", "--ignore-scripts"
  end

  def install
    system "bun", "run", "build"
    system "bun", "prune", "--production"

    # strip the foreign slice of the universal binary to satisfy `brew audit`
    deuniversalize_machos "node_modules/fsevents/fsevents.node" if OS.mac?

    # TODO: replace prebuilt binaries. Partly blocked until libsql-js 0.6.0
    # is released as prior build system is broken with newer Rust.
    #
    # keep only the prebuilt native libraries matching this platform;
    # @libsql suffixes the libc (`darwin-arm64`, `linux-arm64-gnu`) while
    # @seydx/node-av prefixes the package name (`node-av-darwin-arm64`)
    arch = Hardware::CPU.arm? ? "arm64" : "x64"
    os_arch = OS.mac? ? "darwin-#{arch}" : "linux-#{arch}"
    Dir["node_modules/@{libsql,seydx}/*"].each do |dir|
      base = File.basename(dir)
      rm_r(dir) unless base.end_with?(os_arch, "#{os_arch}-gnu")
    end
    rm_r(Dir["node_modules/{@rolldown/binding,lightningcss}-#{os_arch}-musl"]) if OS.linux?

    libexec.install Dir["*"]
    (bin/"lunarr").write_env_script formula_opt_bin("node")/"node", libexec/"scripts/start.mjs",
                                    NODE_ENV:    "production",
                                    FFMPEG_PATH: formula_opt_bin("ffmpeg")/"ffmpeg"
  end

  service do
    run [opt_bin/"lunarr"]
    keep_alive true
    environment_variables LUNARR_DATA_DIR: var/"lunarr"
    log_path var/"log/lunarr.log"
    error_log_path var/"log/lunarr.log"
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/lunarr --version").strip

    port = free_port
    ENV["LUNARR_DATA_DIR"] = (testpath/"data").to_s
    ENV["PORT"] = port.to_s
    with_test_process(bin/"lunarr") do
      output = shell_output("curl --silent --retry 10 --retry-connrefused --retry-delay 3 " \
                            "http://127.0.0.1:#{port}/api/health")
      assert_match "\"ok\":true", output
    end
  end
end
