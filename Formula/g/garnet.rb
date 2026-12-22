class Garnet < Formula
  desc "High-performance cache-store"
  homepage "https://microsoft.github.io/garnet/"
  url "https://github.com/microsoft/garnet/archive/refs/tags/v2.2.15.tar.gz"
  sha256 "d6368eda8bd1342a1daa21dc2df8831250d5f8ae47fef04426b61498767469e2"
  license "MIT"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "bb9487cc1d02eef0619823a5ab317c270bf357f2c0c2171c3e422905699feafc"
    sha256 cellar: :any, arm64_golden_gate: "abc6f9a9787d9c3b4b8737a01fa302359b6e494afd83d485c9c326b0a1dce8b9"
    sha256 cellar: :any, arm64_tahoe:       "92aabb4da56f95a124f48e130ba8c01b7a3bf47fc0413fcd75a8f0f00000095b"
    sha256 cellar: :any, arm64_sequoia:     "52b91f4ca92419e44dc810fe4b5d33f9fb5676184052c78213b8b457ee899b0d"
    sha256 cellar: :any, arm64_linux:       "c41cbb04f82bf532f5ad20ce1cc4a03facf447c5b057286a21d2ff8a474d6598"
    sha256 cellar: :any, x86_64_linux:      "567bbed29c0d321ed2f0a3d3e82b5580603818048bc186e0c1f4dc016b2c952b"
  end

  depends_on "rust" => :build
  depends_on "valkey" => :test
  depends_on "dotnet"

  on_linux do
    depends_on "cmake" => :build
    depends_on "util-linux" => :build
    depends_on "libaio"
  end

  allow_network_access! :test

  def dotnet = dep("dotnet").to_formula

  def fetch
    # .NET named mutexes need `XDG_RUNTIME_DIR` (or `USER`) on Linux, which build containers may lack
    ENV["XDG_RUNTIME_DIR"] = buildpath

    # Restore the same framework and single-file analyzer dependencies used by publish.
    system "dotnet", "restore", "main/GarnetServer/GarnetServer.csproj",
                                "--use-current-runtime",
                                "-p:TargetFrameworks=net#{dotnet.version.major_minor}",
                                "-p:PublishSingleFile=true"
    cd "libs/native/bftree-garnet" do
      system "cargo", "fetch", *std_cargo_fetch_args
    end
  end

  def install
    # .NET named mutexes need `XDG_RUNTIME_DIR` (or `USER`) on Linux, which build containers may lack
    ENV["XDG_RUNTIME_DIR"] = buildpath

    # Ignore dotnet version specification and use homebrew one
    rm "global.json"

    # Drop the prebuilt BfTree binaries; msbuild rebuilds the library with cargo and prefers its copy
    rm_r Dir["libs/native/bftree-garnet/runtimes/*"]

    # The device csproj ships every prebuilt runtime it finds, so drop the ones we can't use
    target_arch = Hardware::CPU.arm? ? "arm64" : "x64"
    native_rid = ("linux-#{target_arch}" if OS.linux?)
    device_runtimes = buildpath/"libs/storage/Tsavorite/cs/src/core/Device/runtimes"
    device_runtimes.each_child { |rid| rm_r(rid) if rid.basename.to_s != native_rid }

    if OS.linux?
      cd "libs/storage/Tsavorite/cc" do
        args = %w[
          -DUSE_URING=OFF
        ]
        system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
        system "cmake", "--build", "build"
        native_dir = device_runtimes/native_rid/"native"
        cp "build/libnative_device.so", native_dir/"libnative_device.so"
        cp "build/libnative_device.so", native_dir/"libnative_device_libaio.so"
      end
    end

    # .NET 10 flags IL3000 here even though Garnet falls back to AppContext.BaseDirectory.
    args = %W[
      --configuration Release
      --framework net#{dotnet.version.major_minor}
      --output #{libexec}
      --no-self-contained
      --use-current-runtime
      -p:TargetFrameworks=net#{dotnet.version.major_minor}
      -p:PublishSingleFile=true
      -p:WarningsNotAsErrors=IL3000
      -p:EnableSourceLink=false
      -p:EnableSourceControlManagerQueries=false
    ]
    system "dotnet", "publish", "main/GarnetServer/GarnetServer.csproj", *args
    (bin/"GarnetServer").write_env_script libexec/"GarnetServer", DOTNET_ROOT: dotnet.opt_libexec

    # Replace universal binaries with their native slices.
    deuniversalize_machos

    # Remove non-native library
    rm libexec/"liblua54.so" if OS.linux? && Hardware::CPU.arm?
  end

  test do
    # The sandbox denies FSEvents, so .NET's config file watcher would hang
    ENV["DOTNET_USE_POLLING_FILE_WATCHER"] = "1" if OS.mac?

    port = free_port
    with_test_process(bin/"GarnetServer", "--port", port.to_s) do
      sleep 3

      output = shell_output("#{formula_opt_bin("valkey")}/valkey-cli -h 127.0.0.1 -p #{port} ping")
      assert_equal "PONG", output.strip
    end
  end
end
