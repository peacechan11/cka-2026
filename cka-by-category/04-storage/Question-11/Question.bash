# Question 11: Restore MariaDB Deployment Using Retained PV

# Task:
# A MariaDB Deployment in the mariadb namespace has been deleted by mistake.
# 1. Create a PersistentVolumeClaim (PVC) named mariadb in the mariadb namespace:
#    - Access mode: ReadWriteOnce
#    - Storage: 250Mi
#    You must use the existing retained PersistentVolume (PV). There is only one existing PV.
# 2. Edit ~/mariadb-deployment.yaml to use the PVC created above.
# 3. Apply the updated Deployment file to the cluster and ensure it is running and stable.
