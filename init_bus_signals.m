ddName = get_param('sim_csas','DataDictionary');
dd = Simulink.data.dictionary.open(ddName);
sec = getSection(dd,'Design Data');

entries = find(sec);

for k = 1:numel(entries)
    name = entries(k).Name;
    value = getValue(entries(k));
    if isa(value,'Simulink.Bus')
        assignin('base',name,value);
    end
end

CC_init = Simulink.Bus.createMATLABStruct('CC');
sense_in_init = Simulink.Bus.createMATLABStruct('sense_in');

assignin('base','CC_init',CC_init);
assignin('base','sense_in_init',sense_in_init);