class Seaweedfs < Formula
  desc "Fast distributed storage system"
  homepage "https://seaweedfs.com"
  url "https://github.com/seaweedfs/seaweedfs.git",
      tag:      "4.56",
      revision: "604d3910123912cf3e0e4208b0bd38f117373fa7"
  license "Apache-2.0"
  head "https://github.com/seaweedfs/seaweedfs.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "25e70ff04a53aabdb7248844f15ddd41d3c9a1172bedf9af3b8af50dd6e7bb96"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8fa019766bba277b8ace3fcd8d9df74a0309820bd5f394a1c384833f9c95a611"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8f3c056247d7557ab237100b4e62eb435a9d8e1e0a3ea732cf5e535ea5f0a83f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "545898f32aa8242ade941db9e03be694a1872a4e2978383e0841c96ab7dbb1b1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3fc096e9269a2ae6e22027b153035643727b5d238e9234cef0fa90c358e31e5e"
    sha256 cellar: :any,                 x86_64_linux:      "a422e89cdc6c7d8db8688e22bf13029a02b2fbc9282a1255d45f17856a3eeb6d"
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
