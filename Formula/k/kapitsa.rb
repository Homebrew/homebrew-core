class Kapitsa < Formula
  desc "Fast local LLM inference for Apple silicon, with an OpenAI-compatible server"
  homepage "https://github.com/nace-ai/kapitsa"
  url "https://github.com/nace-ai/kapitsa/archive/refs/tags/v0.2.43.tar.gz"
  sha256 "0f00c4859524ec1396e9843193576901222483bedd6c1cf481e071df9a66a476"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  depends_on "cmake" => :build
  depends_on "cpp-httplib" => :build
  depends_on arch: :arm64
  depends_on macos: :sonoma

  deny_network_access!

  def install
    # Use Homebrew's cpp-httplib instead of the bundled 0.18.3
    rm "third_party/httplib/httplib.h"
    ln_s formula_opt_include("cpp-httplib")/"httplib.h", "third_party/httplib/httplib.h"
    # cpp-httplib renamed set_url_encode to set_path_encode
    inreplace "src/server/route.cpp", "set_url_encode", "set_path_encode"

    ENV.O3
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build", "--target", "kapitsa", "systemone"

    bin.install "build/kapitsa"
    bin.install "build/systemone" => "kapitsa-systemone"
    bin.install "tools/drex_pointer.py" => "kapitsa-drex-pointer"
    pkgshare.install "LICENSE", "THIRD_PARTY_NOTICES"
    (pkgshare/"bench").install "bench/harness"
  end

  service do
    run [opt_bin/"kapitsa", "serve", "--private"]
    keep_alive successful_exit: false
    log_path var/"log/kapitsa.log"
    error_log_path var/"log/kapitsa.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kapitsa --version")

    doctor = JSON.parse(shell_output("#{bin}/kapitsa doctor --json --models-dir #{testpath}"))
    assert_operator doctor["memory_budget_bytes"], :>, 0
  end
end
