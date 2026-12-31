class Seaweedfs < Formula
  desc "Fast distributed storage system"
  homepage "https://seaweedfs.com"
  url "https://github.com/seaweedfs/seaweedfs.git",
      tag:      "4.60",
      revision: "5bf9deb9ada88f2914da752299aea04c8de224f6"
  license "Apache-2.0"
  head "https://github.com/seaweedfs/seaweedfs.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "e63552f63e19b7c309a86f046fbccf12b75990ffdf3436cb578283da8d291dc4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d449f37ceaf9789ae61eb4743236865d70708b39ebda7e522c1e9330cafc557f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "95eae679b2f36ed0eb5cdcaef46288961cef9101d9210858db80232cf0822a27"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b3e3b46893c1771e1ffa7e29c484a8bcc7eb4ea8a08f767b19cb2943b7f5ea00"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "44a2c15b6ce1356d81eaffd72d91556ae1fe55be83cd52334a7008bf016c3f5c"
    sha256 cellar: :any,                 x86_64_linux:      "fd009a9fac97f0ad2404b31c2e87757bdeae96f3c7e1eacf562aba8de2294e9e"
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
