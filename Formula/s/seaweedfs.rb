class Seaweedfs < Formula
  desc "Fast distributed storage system"
  homepage "https://seaweedfs.com"
  url "https://github.com/seaweedfs/seaweedfs.git",
      tag:      "4.57",
      revision: "7ccf7edddc94ae5a5a86ba8fa34acefbb8a706e1"
  license "Apache-2.0"
  head "https://github.com/seaweedfs/seaweedfs.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "aa84bcb289a62f48f06d3dab57d7a43fd3ca02724d689131149f446a30c7f676"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a8f0f6e06b0d0f1eeaa302737d16e7c777cc121c15b9cd83e8ab3889253a1eea"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3317dde21c5fcf16fb519ce3b41b4fda0c0af6eddb7cdaa88b16249cb1b12788"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a2f549ee564a229fd7d41ac2c1c026a875c2992de6c63419de6adfdf96456485"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5707c89d93cd313711a10e4a67b038f0c227503a975fbd3f26b1af707950d11e"
    sha256 cellar: :any,                 x86_64_linux:      "0eb5306f07330cfc86ec546ba6779a8a2b93d16142989d4995a128f01c5f894b"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[-X github.com/seaweedfs/seaweedfs/weed/util.COMMIT=#{Utils.git_head}]
    system "go", "build", *std_go_args(ldflags:, output: bin/"weed"), "./weed"
    (var/"seaweedfs").mkpath
  end

  service do
    run [opt_bin/"weed", "server", "-dir=#{var}/seaweedfs", "-s3"]
    keep_alive true
    error_log_path var/"log/seaweedfs.log"
    log_path var/"log/seaweedfs.log"
    working_dir var
  end

  test do
    # Start master and volume servers separately as `weed server` links them via `/tmp` sockets the sandbox denies
    master_port = free_port
    volume_port = free_port
    master_grpc_port = free_port
    volume_grpc_port = free_port

    spawn bin/"weed", "master", "-ip=127.0.0.1", "-port=#{master_port}", "-port.grpc=#{master_grpc_port}",
          "-mdir=#{testpath}"
    spawn bin/"weed", "volume", "-ip=127.0.0.1", "-port=#{volume_port}", "-port.grpc=#{volume_grpc_port}",
          "-dir=#{testpath}", "-master=127.0.0.1:#{master_port}.#{master_grpc_port}"
    sleep 30

    # Upload a test file. Volumes are created lazily, so grow one first.
    system "curl", "-s", "http://localhost:#{master_port}/vol/grow?count=1&replication=000"
    fid = JSON.parse(shell_output("curl -s http://localhost:#{master_port}/dir/assign"))["fid"]
    system "curl", "-F", "file=@#{test_fixtures("test.png")}", "http://localhost:#{volume_port}/#{fid}"

    # Download and validate uploaded test file against the original
    expected_sum = Digest::SHA256.hexdigest(File.read(test_fixtures("test.png")))
    actual_sum = Digest::SHA256.hexdigest(shell_output("curl http://localhost:#{volume_port}/#{fid}"))
    assert_equal expected_sum, actual_sum
  end
end
