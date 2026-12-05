class Encore < Formula
    desc "The static analysis-powered Go framework for building backend applications"
    homepage "https://encore.dev"
    license "Mozilla Public License, version 2.0"
    head "https://github.com/encoredev/encore.git", branch: "v1"

    release_version = "1.58.11"
    checksums = {
        "darwin_arm64" => "c14483f258a24ce591d1dfd676c2c4e45d302d6d5032e4bfc9dc184136ffccc6",
        "darwin_amd64" => "b34822a887aa97f30592d831bb3ac571a0562c233a8563b0684e755b17be5c29",
        "linux_arm64"  => "5647d80192f0ceed4a554fe743fef7a48395e31a683579cb260bf2f768743ab8",
        "linux_amd64"  => "5f25a4e72ed07ad12c1970200bc7fee4c7975b918269eb9794bb6b16f50b69cc",
    }

    arch = "arm64"
    platform = "darwin"
    on_intel do
        arch = "amd64"
    end
    on_linux do
        platform = "linux"
    end

    url "https://d2f391esomvqpi.cloudfront.net/encore-#{release_version}-#{platform}_#{arch}.tar.gz"
    version release_version
    sha256 checksums["#{platform}_#{arch}"]

    def install
        libexec.install Dir["*"]

        helper = libexec/"bin/git-remote-encore"
        bin.install_symlink Dir[libexec/"bin/*"] - [helper.to_s]

        # `git push` to an encore:// remote runs git-remote-encore, which git
        # finds on PATH by that exact name, so only one formula can link it.
        # A v2 formula's pushes the same way, so it is left in place; this
        # formula's own, from the version being upgraded, is replaced.
        linked = HOMEBREW_PREFIX/"bin/git-remote-encore"
        other_formula = linked.exist? && !linked.realpath.to_s.start_with?("#{HOMEBREW_CELLAR}/#{name}/")
        bin.install_symlink helper unless other_formula


        # Install bash completion
        output = Utils.safe_popen_read(bin/"encore", "completion", "bash")
        (bash_completion/"encore").write output

        # Install zsh completion
        output = Utils.safe_popen_read(bin/"encore", "completion", "zsh")
        (zsh_completion/"_encore").write output

        # Install fish completion
        output = Utils.safe_popen_read(bin/"encore", "completion", "fish")
        (fish_completion/"encore.fish").write output
    end

    test do
        system "#{bin}/encore", "check"
    end
end
