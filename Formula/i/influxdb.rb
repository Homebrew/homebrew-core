class Influxdb < Formula
  desc "Time series, events, and metrics database"
  homepage "https://influxdata.com/time-series-platform/influxdb/"
  url "https://github.com/influxdata/influxdb.git",
      tag:      "v3.12.4",
      revision: "4f12e593bd7f24a2df517a0cf32b126919934581"
  license any_of: ["Apache-2.0", "MIT"]
  compatibility_version 1
  head "https://github.com/influxdata/influxdb.git", branch: "main"

  # Upstream no longer creates releases for tags on GitHub, so we check the
  # version in the install script instead.
  livecheck do
    url "https://www.influxdata.com/d/install_influxdb3.sh"
    regex(/^INFLUXDB_OSS_VERSION=["']v?(\d+(?:\.\d+)+)["']$/i)
  end

  bottle do
    manifest_sha256 "d382d27a5e635bd8f23a2ccdf6c23c70852649ecf579e0e1f1e3c99ac3af5317"
    sha256 cellar: :any, arm64_golden_gate: "63469de3a9b0ae1554700a2147470fed06a2d870ed3f885c4cbf4208fe72741a"
    sha256 cellar: :any, arm64_tahoe:       "6e38c6cbda24fc9ac7624bf5536d5f7adf9971caaaca982eb7dc5f57d5e4ab25"
    sha256 cellar: :any, arm64_sequoia:     "56864f140345ea4a1c594903a30af2e82039131e987a6b2e10b3d9a202eaad3c"
    sha256 cellar: :any, arm64_linux:       "3c95a257b3ef9e17410c542dfa590ff9efad8e5b3a6c7f1d9c36bc9a9b21630f"
    sha256 cellar: :any, x86_64_linux:      "4d727f8256ccdcfeaa202af80adfc75d2389cc345eee4446bc9da3f8f1696986"
  end

  depends_on "pkgconf" => :build
  depends_on "protobuf" => :build
  depends_on "rust" => :build
  depends_on "python@3.15"

  uses_from_macos "bzip2"

  allow_network_access! :test

  def fetch
    # Remove local development overrides which isn't used in upstream CI
    rm ".cargo/config.toml"

    system "cargo", "fetch", *std_cargo_fetch_args

    # We build iox_query_udf now as it needs to fetch a WASM binary.
    # TODO: consider building from source. This may require patching build.rs
    # See https://github.com/influxdata/influxdb/blob/main/core/iox_query_udf/build.rs
    cargo_args = std_cargo_args.reject { |arg| arg["--root"] || arg["--path"] }
    system "cargo", "build", "--package", "iox_query_udf", "--release", *cargo_args
  end

  def install
    ENV["PYO3_PYTHON"] = python3
    ENV["PYTHON_SYS_EXECUTABLE"] = python3

    # Work around SIGKILL on arm64 linux runner from fat LTO
    github_arm64_linux = OS.linux? && Hardware::CPU.arm? &&
                         ENV["HOMEBREW_GITHUB_ACTIONS"].present? &&
                         ENV["GITHUB_ACTIONS_HOMEBREW_SELF_HOSTED"].blank?
    ENV["CARGO_PROFILE_RELEASE_LTO"] = "thin" if github_arm64_linux

    system "cargo", "install", *std_cargo_args(path: "influxdb3")
  end

  service do
    run [opt_bin/"influxdb3", "serve"]
    keep_alive true
    working_dir var
    environment_variables INFLUXDB3_NODE_ID:      "default",
                          INFLUXDB3_OBJECT_STORE: "file",
                          INFLUXDB3_DATA_DIR:     var/"lib/influxdb"
    log_path var/"log/influxdb/influxdb3.log"
    error_log_path var/"log/influxdb/influxdb3.log"
  end

  test do
    port = free_port
    host = "http://localhost:#{port}"
    with_test_process(bin/"influxdb3", "serve",
                      "--node-id", "node1",
                      "--object-store", "file",
                      "--data-dir", testpath/"influxdb_data",
                      "--http-bind", "0.0.0.0:#{port}") do
      sleep 5

      curl_output = shell_output("curl --silent --head #{host}")
      assert_match "401 Unauthorized", curl_output
    end
  end
end
