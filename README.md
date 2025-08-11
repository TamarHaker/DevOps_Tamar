# Tamar DevOps MBJ Infrastructure

פרויקט Terraform לניהול תשתית GCP עם Managed Instance Groups

## מבנה הפרויקט

```
├── modules/
│   └── mig-module/          # Module לניהול MIG, Health Check, ו-Firewall Rules
├── testing/                 # סביבת בדיקה
├── production/             # סביבת ייצור
├── startup.sh              # סקריפט התקנת Nginx
└── service-account-key.json # מפתח Service Account (לא נכלל ב-Git)
```

## דרישות מוקדמות

1. **Service Account Key**: יש להוסיף את קובץ `service-account-key.json` לתיקיית הפרויקט
2. **Terraform**: גרסה 1.0+
3. **GCP Project**: עם הפעלת Compute Engine API

## הוראות הפעלה

### סביבת בדיקה (Testing)

```bash
cd testing
terraform init
terraform plan
terraform apply
```

### סביבת ייצור (Production)

```bash
cd production
terraform init
terraform plan
terraform apply
```

### הרסת סביבות

```bash
# בדיקה
cd testing
terraform destroy

# ייצור
cd production
terraform destroy
```

## תכונות

### עיקרון "Least Privilege"
- Firewall rules מוגבלים לפורטים הנדרשים בלבד
- Health check traffic מוגבל לטווח IP של Google בלבד
- Network tags לזיהוי מדויק של instances

### הבדלים בין סביבות

| Feature | Testing | Production |
|---------|---------|------------|
| Machine Type | e2-micro | e2-medium |
| Preemptible | Yes | No |
| Min Replicas | 1 | 2 |
| Max Replicas | 2 | 5 |

### Resources שנוצרים

- **Instance Template**: תבנית עם Nginx
- **Managed Instance Group**: עם auto healing
- **Health Check**: HTTP על פורט 80
- **Autoscaler**: scaling אוטומטי
- **Firewall Rules**: HTTP traffic ו-health checks

## שמות Resources

כל השמות מתחילים עם `{environment}-tamar-` (למשל: `test-tamar-mig`, `prod-tamar-template`)

## בדיקת תקינות

לאחר ההפעלה, תוכל לגשת לאפליקציה דרך ה-IP החיצוני של ה-instances ולראות "Hello World".
