class Activemq < Formula
  desc "Apache ActiveMQ: powerful open source messaging server"
  homepage "https://activemq.apache.org/"
  url "https://www.apache.org/dyn/closer.lua?path=activemq/6.4.1/apache-activemq-6.4.1-bin.tar.gz"
  mirror "https://archive.apache.org/dist/activemq/6.4.1/apache-activemq-6.4.1-bin.tar.gz"
  sha256 "0a4d73ee581f0abd75397cb0ba7e0d187025a3ddee19ae815eacaeb01fff4dfb"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "3000f3a5f43f1af56cd9113384f9355ab9f727cf247395e8f648907a024e8c06"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f0ee4c0fddffbe2891a400a03bbfe0e9c733140c342a76e1fd7d0750e18e1a37"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "52019b0620a00f019fc40c9e8e1428a01830bad9711d169f9762497a83b0fcaa"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "087ff33b5cb922a128a7b9620abf5e01717a289e9b334df2df46403322855a57"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d477f20fabb58a5b6737f3938ba5617359e4a1ba4e2447755001aa047b7511c7"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "56e3916e09c73308da1dac8777a1be2b978654622f66e8d2bca1907c22beeac2"
  end

  depends_on "java-service-wrapper"
  depends_on "openjdk"

  deny_network_access!

  def install
    if OS.mac?
      wrapper_dir = "macosx"
    else
      # https://github.com/apache/activemq/blob/main/assembly/src/release/bin/linux-x86-64/activemq#L176-L183
      arch = if Hardware::CPU.intel?
        "x86"
      else
        Utils.safe_popen_read("uname", "-p").downcase.strip
      end
      wrapper_dir = "#{OS.kernel_name.downcase}-#{arch}-#{Hardware::CPU.bits}"
      odie "Remove workaround for arm64 linux!" unless buildpath.glob("bin/linux-{arm,aarch}*").empty?
      mv "bin/linux-x86-64", "bin/#{wrapper_dir}" unless Hardware::CPU.intel?
    end

    useless = OS.mac? ? "linux" : "macosx"
    rm_r buildpath.glob("bin/#{useless}*")
    rm buildpath.glob("bin/#{wrapper_dir}/{wrapper,libwrapper.{so,jnilib}}")

    libexec.install buildpath.children
    (bin/"activemq").write_env_script libexec/"bin/activemq", Language::Java.overridable_java_home_env

    wrapper = formula_opt_libexec("java-service-wrapper")
    wrapper_dir = libexec/"bin"/wrapper_dir
    ln_sf wrapper/"bin/wrapper", wrapper_dir/"wrapper"
    libext = OS.mac? ? "jnilib" : "so"
    ln_sf wrapper/"lib/libwrapper.#{libext}", wrapper_dir/"libwrapper.#{libext}"
    ln_sf wrapper/"lib/wrapper.jar", wrapper_dir/"wrapper.jar"
  end

  service do
    run [opt_bin/"activemq", "console"]
    working_dir opt_libexec
  end

  test do
    system bin/"activemq", "browse", "-h"
  end
end
