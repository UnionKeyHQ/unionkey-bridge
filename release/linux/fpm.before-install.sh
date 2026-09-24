getent group plugdev >/dev/null || groupadd -r plugdev
getent group unionkeyd >/dev/null || groupadd -r unionkeyd
getent passwd unionkeyd >/dev/null || useradd -r -g unionkeyd -d /var -s /bin/false -c "UnionKey Bridge" unionkeyd
usermod -a -G plugdev unionkeyd
touch /var/log/unionkeyd.log
chown unionkeyd:unionkeyd /var/log/unionkeyd.log
chmod 660 /var/log/unionkeyd.log
