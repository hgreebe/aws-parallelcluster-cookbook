require 'spec_helper'

describe 'aws-parallelcluster-environment::restore_home_shared_data' do
  for_all_oses do |platform, version|
    context "on #{platform}#{version}" do
      cached(:exec_tmp_dir) { '/FAKE_EXEC_TMP_DIR' }
      cached(:chef_run) do
        runner = runner(platform: platform, version: version) do |node|
          node.override['cluster']['node_type'] = 'HeadNode'
          node.override['cluster']['exec_tmp_dir'] = exec_tmp_dir
        end
        runner.converge(described_recipe)
      end

      it 'keeps the mode of /home before restoring its data' do
        is_expected.to run_bash('Restore /home')
        code = chef_run.bash('Restore /home').code
        chmod = "chmod --reference=/home #{exec_tmp_dir}/home"
        rsync = "rsync -a --ignore-existing #{exec_tmp_dir}/home/ /home"
        expect(code).to include(chmod)
        expect(code.index(chmod)).to be < code.index(rsync)
      end
    end
  end
end
